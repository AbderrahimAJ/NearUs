# NearUs

> A little closer, wherever you are.

NearUs is an Android app for people who are far apart. Two people connect with a private invitation code, agree to share their locations, see each other on a map with the straight-line distance between them, and talk through private real-time messages. It is built to support many connections, not just one.

## Status

**Phase 1 (Foundation) is in progress.** A row is marked done only after GitHub Actions confirmed it.

| Area | State |
|---|---|
| Repository, CI (format, analyze, test) | Done. Passing on `main` |
| Debug and release APK builds in GitHub Actions | Done. Both build and upload artifacts |
| Android project (`com.abderrahim.nearus`) | Done |
| Branding, light and dark themes, launcher icon | Done. Not yet checked on a physical phone |
| Welcome and onboarding screens | Done. Covered by widget tests; not yet checked on a physical phone |
| Authentication (sign up, login, reset) | **Pending**. Needs the Supabase project |
| Database schema and Row Level Security | **Pending** |
| Maps, location sharing, distance | **Pending** (Phase 2) |
| Messaging | **Pending** (Phase 3) |
| Push notifications, offline polish | **Pending** (Phase 4) |

Screens that depend on pending features say so on screen. No fake data is shown.

## Tech stack

Flutter and Dart, Supabase (Auth, PostgreSQL, Realtime), OpenStreetMap with MapLibre, GitHub Actions. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Getting the app

Every push and pull request builds Android APKs in GitHub Actions:

1. Open the **Actions** tab, then **Build APK**, then the latest successful run.
2. Download `nearus-debug-apk` (or `nearus-release-apk`) from **Artifacts**.
3. Unzip it and install `app-debug.apk` on an Android phone (allow installs from unknown sources).

The release APK is currently signed with the debug key. Proper release signing is pending (see [docs/SETUP.md](docs/SETUP.md)).

## Developing

See [docs/SETUP.md](docs/SETUP.md) for local setup, build configuration and the Supabase checklist.

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

The app starts without Supabase credentials and tells you the backend is not configured.

## Workflow

- `main` is always releasable. CI must be green before merging.
- Work happens on `feature/*` branches and lands through pull requests.
- Commits use [Conventional Commits](https://www.conventionalcommits.org/) style (`feat:`, `fix:`, `chore:`, `docs:`).

## Privacy

NearUs is designed so that you control your location. See [docs/PRIVACY.md](docs/PRIVACY.md).
