# Anonymous Music

Mobile music player: only iOS/Android. No subscription, no account, no registration.
Local-first: likes, playlists, history, queue, settings — stored on device.
Anonymous device ID (UUID v4) kept in secure storage, never sent to server.
Catalog: Audius (music) + Radio Browser (radio).

## Build APK via GitHub Actions

1. Push any change to `main` (or use **Actions > Build APK > Run workflow**).
2. Wait 3–7 minutes.
3. Open completed workflow run > **Artifacts** > download **app-debug-apk.zip**.
4. Inside — `app-debug.apk`, ready for install.

## How the build works

- GitHub Actions uses `flutter create` to generate the Android skeleton.
- Then patches it with our `patches/` files (manifest, gradle config).
- Runs `flutter pub get`, `build_runner`, `flutter build apk --debug`.
- Uploads `app-debug.apk` as an artifact.

## Repo contents

- `lib/` — Dart source (screens, services, database, models, providers)
- `patches/` — Android config overrides applied during CI build
- `pubspec.yaml` — dependencies
- `.github/workflows/build.yml` — CI pipeline