# NearUs

> A little closer, wherever you are.

NearUs is an Android app for people who are far apart. People connect with a private invitation code, explicitly agree to share locations, see each other on a map with straight-line distance, and exchange private real-time messages.

## Current status

The project is in early development. Only features confirmed by CI are marked implemented.

| Area | State |
|---|---|
| Flutter Android foundation, themes and onboarding | Implemented; physical-device review pending |
| CI, analyzer, tests and APK artifacts | Implemented on `main` |
| Anonymous Supabase authentication | In development on `feature/anonymous-auth-logo`; requires Supabase setup |
| Private profile table and RLS | Migration added on feature branch; not yet applied to a Supabase project |
| Invitation codes and connections | Not implemented |
| Maps and location sharing | Not implemented |
| Messaging | Not implemented |
| Push notifications and background location | Not implemented |

The initial account model is anonymous: no email, password or Google sign-in. Supabase still creates a unique user identity behind the scenes. During this early test phase, uninstalling the app or clearing its data can make that identity unrecoverable.

## Tech stack

Flutter/Dart, Riverpod, go_router, Supabase Auth/Postgres/Realtime, MapLibre, and GitHub Actions. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Get a test APK

1. Open the **Actions** tab, then **Build APK**, then the latest successful run.
2. Download the `nearus-debug-apk` artifact.
3. Unzip it and install `app-debug.apk` on an Android phone.

The release APK is currently signed with a debug key and is not Play Store ready.

## Development

See [docs/SETUP.md](docs/SETUP.md). Run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

Never put a Supabase service-role/secret key in the mobile app or GitHub build variables.

## Workflow

- `main` should remain buildable.
- Work on `feature/*` branches and merge through reviewed pull requests after CI passes.
- Use Conventional Commits.

## Privacy

Location sharing will be explicit and revocable. The current profile migration restricts profile reads and writes to the authenticated user. See [docs/PRIVACY.md](docs/PRIVACY.md).
