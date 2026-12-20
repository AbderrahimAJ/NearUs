# NearUs setup

## 1. Requirements

- Flutter stable (Dart 3.7+)
- Android SDK and JDK 17
- Android phone or emulator

## 2. Create the free Supabase project

1. Create a free account at https://supabase.com/dashboard.
2. Choose **New project**, select an organization, give it a name such as `NearUs-dev`, choose a strong database password and a nearby region.
3. Choose the Free plan. Do not enable paid add-ons.
4. Wait for the project to finish provisioning.
5. Open **Project Settings → API** (or the API Keys page in the current dashboard).
6. Copy the **Project URL** and the **publishable/anon client key**. These are public client values. Never copy a `service_role` or secret key into the app.

## 3. Enable anonymous sign-in

In the Supabase dashboard open **Authentication → Sign In / Providers** (the label may vary slightly), find **Anonymous Sign-Ins**, and enable it.

Anonymous users are still authenticated Supabase users and receive a unique user ID. The app restores the locally persisted session when possible. If the app is uninstalled or its data is cleared before a future account-linking feature exists, the user may lose access to that identity.

## 4. Apply the database migration

Open **SQL Editor → New query**, paste the contents of:

`supabase/migrations/202612200001_profiles.sql`

Run it. This creates the profile table and Row Level Security policies. Each anonymous user can only read and edit their own profile.

## 5. Configure the Flutter build

The app reads these build-time values:

| Name | Value |
|---|---|
| `SUPABASE_URL` | Project URL, e.g. `https://your-project-ref.supabase.co` |
| `SUPABASE_ANON_KEY` | Publishable/anon client key |

Local run:

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-client-key
```

## 6. Configure GitHub Actions

In **AbderrahimAJ/NearUs → Settings → Secrets and variables → Actions**, create repository secrets:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

The Build APK workflow passes these into the Flutter build. Without them, the APK still builds but account creation stays disabled and clearly explains why.

## 7. Verify

```bash
flutter analyze
flutter test
flutter build apk --debug \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-public-client-key
```

Install the debug APK on two devices only after anonymous account creation is confirmed on one device. Invitations, location sharing and messaging are separate future phases and are not implied to work yet.

## Security rules

- Never put the Supabase `service_role` or secret key in Flutter, GitHub Actions build secrets, or source control.
- Do not disable Row Level Security to make a test pass.
- Do not treat a locally generated ID or demo value as an authenticated account.
- Do not add location permissions until the app has a clear, user-controlled location-sharing flow.
- Release APKs currently use a debug signing key and are for testing only.
