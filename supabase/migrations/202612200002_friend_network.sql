-- Private friend network for NearUs.
-- Invite codes are random, non-sensitive identifiers; profiles remain private.
alter table public.profiles
  add column if not exists invite_code text;

update public.profiles
set invite_code = upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))
where invite_code is null;

alter table public.profiles
  alter column invite_code set default upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)),
  alter column invite_code set not null;

create unique index if not exists profiles_invite_code_unique
  on public.profiles (invite_code);

create table if not exists public.friend_requests (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  receiver_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'declined')),
  created_at timestamptz not null default now(),
  responded_at timestamptz,
  constraint friend_request_not_self check (sender_id <> receiver_id)
);

create unique index if not exists one_pending_friend_request
  on public.friend_requests (sender_id, receiver_id)
  where status = 'pending';

create table if not exists public.friendships (
  user_id uuid not null references auth.users(id) on delete cascade,
  friend_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  constraint friendship_not_self check (user_id <> friend_id)
);

alter table public.friend_requests enable row level security;
alter table public.friendships enable row level security;

drop policy if exists "Participants can view friend requests" on public.friend_requests;
create policy "Participants can view friend requests"
  on public.friend_requests for select to authenticated
  using (auth.uid() = sender_id or auth.uid() = receiver_id);

drop policy if exists "Users can send their own requests" on public.friend_requests;
create policy "Users can send their own requests"
  on public.friend_requests for insert to authenticated
  with check (auth.uid() = sender_id and sender_id <> receiver_id);

drop policy if exists "Recipients can respond to requests" on public.friend_requests;
create policy "Recipients can respond to requests"
  on public.friend_requests for update to authenticated
  using (auth.uid() = receiver_id and status = 'pending')
  with check (auth.uid() = receiver_id and status in ('accepted', 'declined'));

drop policy if exists "Users can view their own friendships" on public.friendships;
create policy "Users can view their own friendships"
  on public.friendships for select to authenticated
  using (auth.uid() = user_id);

create or replace function public.add_friendship_after_accept()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status = 'accepted' and old.status = 'pending' then
    insert into public.friendships (user_id, friend_id)
    values (new.sender_id, new.receiver_id), (new.receiver_id, new.sender_id)
    on conflict do nothing;
    new.responded_at = now();
  elsif new.status = 'declined' and old.status = 'pending' then
    new.responded_at = now();
  end if;
  return new;
end;
$$;

drop trigger if exists friend_request_response on public.friend_requests;
create trigger friend_request_response
before update of status on public.friend_requests
for each row execute function public.add_friendship_after_accept();

create or replace function public.send_friend_request(p_invite_code text)
returns table(request_id uuid, recipient_name text)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_receiver uuid;
  v_name text;
  v_request uuid;
begin
  if auth.uid() is null then
    raise exception 'You must be signed in.';
  end if;

  select p.id, p.display_name into v_receiver, v_name
  from public.profiles p
  where upper(p.invite_code) = upper(trim(p_invite_code));

  if v_receiver is null then
    raise exception 'That invite code was not found.';
  end if;
  if v_receiver = auth.uid() then
    raise exception 'That is your own invite code.';
  end if;
  if exists (
    select 1 from public.friendships f
    where f.user_id = auth.uid() and f.friend_id = v_receiver
  ) then
    raise exception 'You are already connected.';
  end if;
  if exists (
    select 1 from public.friend_requests r
    where r.sender_id = v_receiver and r.receiver_id = auth.uid()
      and r.status = 'pending'
  ) then
    raise exception 'This person has already invited you. Check incoming requests.';
  end if;

  insert into public.friend_requests (sender_id, receiver_id)
  values (auth.uid(), v_receiver)
  returning id into v_request;

  return query select v_request, v_name;
exception
  when unique_violation then
    raise exception 'A pending invitation already exists.';
end;
$$;

create or replace function public.get_my_friends()
returns table(friend_id uuid, display_name text, invite_code text)
language sql
stable
security definer
set search_path = public
as $$
  select p.id, p.display_name, p.invite_code
  from public.friendships f
  join public.profiles p on p.id = f.friend_id
  where f.user_id = auth.uid()
  order by p.display_name;
$$;

create or replace function public.get_my_incoming_requests()
returns table(
  request_id uuid,
  sender_id uuid,
  sender_name text,
  sender_invite_code text,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select r.id, p.id, p.display_name, p.invite_code, r.created_at
  from public.friend_requests r
  join public.profiles p on p.id = r.sender_id
  where r.receiver_id = auth.uid() and r.status = 'pending'
  order by r.created_at desc;
$$;

create or replace function public.respond_to_friend_request(
  p_request_id uuid,
  p_accept boolean
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_updated integer;
begin
  update public.friend_requests
  set status = case when p_accept then 'accepted' else 'declined' end
  where id = p_request_id
    and receiver_id = auth.uid()
    and status = 'pending';

  get diagnostics v_updated = row_count;
  if v_updated = 0 then
    raise exception 'This invitation is no longer available.';
  end if;
end;
$$;

revoke all on function public.send_friend_request(text) from public;
revoke all on function public.get_my_friends() from public;
revoke all on function public.get_my_incoming_requests() from public;
revoke all on function public.respond_to_friend_request(uuid, boolean) from public;
grant execute on function public.send_friend_request(text) to authenticated;
grant execute on function public.get_my_friends() to authenticated;
grant execute on function public.get_my_incoming_requests() to authenticated;
grant execute on function public.respond_to_friend_request(uuid, boolean) to authenticated;
grant select on public.friend_requests, public.friendships to authenticated;
