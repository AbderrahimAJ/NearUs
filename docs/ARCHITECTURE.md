# Architecture

Feature-first Flutter project. UI talks to repositories, repositories talk to Supabase. Features never call Supabase directly.

```
lib/
  main.dart, app.dart      entry point, MaterialApp.router
  core/                    theme, router, config, shared widgets, utils
  data/                    Supabase client and repositories (added with auth)
  features/
    onboarding/  auth/  home/  distance/  connections/  messaging/  profile/
supabase/migrations/       SQL schema and RLS policies
test/                      unit and widget tests
.github/workflows/         ci.yml, build-apk.yml, bootstrap-android.yml
```

## Decisions

- **State:** Riverpod (`Notifier`). **Navigation:** go_router with a redirect for the onboarding gate.
- **Config:** `--dart-define` values read in `AppConfig`; the app runs without them.
- **Maps:** MapLibre with OpenStreetMap tiles (no paid API). OSM's public tile servers are for light use, so a free-tier tile provider will replace them before wide release.
- **Backend:** Supabase Auth, PostgreSQL with RLS on every sensitive table, Realtime for locations and messages.
- **Location data:** one latest row per user (upsert), no history. Readable only through an active, unrevoked share.
- **Invitation codes:** random, single-use, expiring, redeemed through a database function.
- **Distance:** Haversine straight-line distance, always labelled as straight-line, never as driving distance.

## Planned tables

`profiles`, `connections`, `location_shares`, `locations`, `conversations`, `messages`, `device_tokens`.

## Phases

1. Foundation: scaffold, CI, branding, onboarding, auth, schema and RLS
2. Location: permissions, map, sharing, distance
3. Messaging
4. Polish: animations, offline handling, notifications, privacy and security testing
5. Release: signed APK, two-device verification, documentation
