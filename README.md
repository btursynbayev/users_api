# Users — Flutter REST client

A Flutter app for browsing users from a REST API, with sign-in, city filtering, cached offline data, and a no-network demo mode.

<!-- Add current app-list and offline/error screenshots at docs/list.png and docs/offline.png. -->

## Run it

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true        # no network needed
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

The release APK is published only after signing and on-device checks are complete.

## Architecture

- `features/users/` — UsersScreen, UsersModel, repository interface and HTTP implementation.
- `core/api/` — ApiClient builds HTTPS requests, enforces a 10-second timeout, and maps failures to ApiException.
- Repositories hide the data source; `test/fakes/fake_user_repository.dart` supplies deterministic demo data.
- `features/settings/` persists preferences; `core/storage/secure_store.dart` keeps authentication tokens in secure storage.
- The Practices 11–13 suite had 8 tests before these changes; rerun `flutter test` to confirm the current count.

## Decisions

- Build-time environment names are read only in `lib/core/env.dart`; `USE_FAKES` selects a repository at startup.
- A developer host override is shown only in debug mode and stored in shared preferences.
- Signing keys and key properties are excluded from Git.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| App and release | Project owner | Peer reviewer |

## Release checklist

- [ ] Application ID and version verified (`pubspec.yaml`, Gradle).
- [ ] Upload key generated outside the repository and backed up off-device.
- [ ] `android/key.properties` configured and ignored; no secrets in Git history.
- [ ] Release APK signature verified with `keytool -printcert`.
- [ ] Local, staging, production, and fakes configurations verified.
- [ ] About screen reports version, build, mode, environment, and host.
- [ ] Debug-only host override is absent from release.
- [ ] App icon generated and checked on launcher.
- [ ] Splash generated and checked on Android 12+.
- [x] App display name is Users (`android/app/src/main/AndroidManifest.xml`); INTERNET permission is declared there.
- [ ] Release APK built with obfuscation and symbols archived.
- [ ] APK size compared with debug APK.
- [ ] APK installed from file on a real phone using mobile data.
- [ ] Offline, denied-camera, rotation, and About checks recorded; screenshots attached.
- [ ] GitHub Release published with APK after all above checks.
