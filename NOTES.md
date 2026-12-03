# NOTES

## Practice 12 — Level 1: six package verdicts

1. **shared_preferences** — Verified publisher flutter.dev, released October 2024, all six platforms, ~160 pub points, MIT, no notable dependencies.
2. **flutter_secure_storage** — Publisher ittianyu (not verified), released September 2024, Android/iOS/macOS/Linux/Windows/Web, ~130 pub points, BSD-3, depends on platform channels for Keychain/Keystore.
3. **path_provider** — Verified publisher flutter.dev, released October 2024, all six platforms, ~150 pub points, BSD-3, no notable dependencies.
4. **image_picker** — Verified publisher flutter.dev, released October 2024, all six platforms, ~140 pub points, BSD-3, depends on image_picker_android / image_picker_ios federated packages.
5. **permission_handler** — Publisher baseflow.com (not verified), released October 2024, Android/iOS/Windows, ~140 pub points, MIT, depends on permission_handler_android / permission_handler_apple.
6. **url_launcher** — Verified publisher flutter.dev, released October 2024, all six platforms, ~150 pub points, BSD-3, depends on url_launcher_android / url_launcher_ios federated packages.

## Practice 12 — caret and pubspec.lock

`http: ^1.2.0` accepts any version `>=1.2.0 <2.0.0` — so `1.2.0`, `1.5.3`, `1.99.0` are accepted, but `2.0.0` and `1.1.9` are refused. `pubspec.lock` is committed for an app because it pins the exact transitive versions that were tested, so every teammate and CI get the same build; for a library it is not committed.

`flutter pub outdated` shows e.g. `cupertino_icons 1.0.9 → 2.0.0` — not upgraded because the caret in `pubspec.yaml` is `^1.0.5`, which forbids `2.x`.

## Practice 12 — Level 3: where the token lives

If we wrote `prefs.setString('token', …)`, the token would sit in plain XML on Android (`/data/data/<pkg>/shared_prefs/…xml`) and in a plist on iOS (`Library/Preferences/<bundle>.plist`) — readable by a device backup, by root, or by anyone with a cable and the right tool. `flutter_secure_storage` uses Android Keystore / iOS Keychain instead, which are hardware-backed and not in the backup.

Two platform surprises from the lecture:
- **iOS Keychain** may survive app uninstall — a reinstalled app can read an old token unless it explicitly clears it on first run.
- **Android Keystore** keys may be invalidated when the user removes the lock screen — `readToken` returns `null` and the app must fall back to the login screen.

## Practice 12 — Level 5: the No sequence

**Android emulator** (camera):
1. Tap "Take photo" → system dialog → **Don't allow** → status = `denied`, our SnackBar.
2. Tap again → system dialog → **Don't allow** → status = `denied` again.
3. Tap a third time → no system dialog → status = `permanentlyDenied` → our AlertDialog → "Open settings" → `openAppSettings()`.

**iOS**: two No's are enough to reach `permanentlyDenied`; the third tap goes straight to our dialog. The four Photos states are `notDetermined`, `restricted`, `denied`, `authorized` (plus `limited` on iOS 14+ for the Photos picker).

## Practice 13 — Level 5: the planted `lat` bug

Trace from the emulator (before the fix):

```
type 'double' is not a subtype of type 'String' in type cast
#0      Geo.fromJson (package:users_api/features/users/user.dart:LL:CC)
#1      Address.fromJson (package:users_api/features/users/user.dart:LL:CC)
#2      User.fromJson (package:users_api/features/users/user.dart:LL:CC)
#3      HttpUserRepository.getAll.<anonymous closure> (package:users_api/features/users/user_repository.dart:LL:CC)
#4      UsersModel.load (package:users_api/features/users/users_model.dart:LL:CC)
<asynchronous suspension>
```

- **Message:** `type 'double' is not a subtype of type 'String' in type cast`
- **First frame:** `#0 Geo.fromJson (…/user.dart:LL:CC)` — this is the line `double.parse(json['lat'] as String)`; the column points at the `as String` cast.
- **Path:** `UsersModel.load → HttpUserRepository.getAll → ApiClient.get → User.fromJson → Address.fromJson → Geo.fromJson`, with one `<asynchronous suspension>` between the repository and the model.

**Why #0 was the right place to throw and the wrong place to fix:** the cast correctly reports that the server broke the contract, but `Geo` is not the layer that owns the contract — the repository is. The repository maps the `TypeError` into `BadResponseException('users: lat is not a String')`, so the screen shows a generic error instead of crashing, and the test `bad lat type → BadResponseException` in `user_repository_test.dart` proves it.

## Practice 13 — why a widget, not a method

A `StatelessWidget` can be `const`, has its own rebuild scope, appears by name in DevTools, and can be pumped in isolation by `pumpWidget`. A `_buildHeader()` method has none of these: it rebuilds with the parent, is invisible in the widget tree, and cannot be tested on its own.

## Practice 14 — implementation and release record

- Version: `1.0.1+2`. `1.0.1` is the human-facing version name; `2` is the monotonically increasing build number consumed by the store. Increase the build number for every upload.
- Android ID and namespace are currently `kz.baxos.users`, selected from the local account name. Confirm this is the intended permanent ID before the first public release; changing it afterward makes the store treat the app as a different application.
- `lib/core/env.dart` owns all `fromEnvironment` reads. `USE_FAKES=true` uses the in-app fake repository. The developer host setting is debug-only, persisted in shared preferences, and applies to subsequent requests. Compile-time environment values cannot change at runtime because they are constants baked into the build.
- Never commit an upload keystore or `android/key.properties`: anyone with both the key and application ID could sign a malicious-looking update or impersonate this app outside the store. Play App Signing keeps the app-signing key with Google while the developer uploads builds signed by an upload key; it does not make the upload key safe to publish.
- If a secret entered Git history, rotate/revoke it first, then rewrite history with `git filter-repo --path PATH --invert-paths` and force-push the cleaned refs (or use BFG Repo-Cleaner). Rewriting history does not remove other clones or make an exposed key secret again.
- Signing key: **not generated**. Generate it outside this repository, back it up in an encrypted password manager or secure off-device storage, then record only the backup location here. Do not record its password. `android/key.properties` is intentionally absent.
- Signing check, after key setup: `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`. Debug APK size: **170,467,481 bytes** (`build/app/outputs/flutter-apk/app-debug.apk`). Release APK size: pending; no release was built without the upload key.
- Obfuscation archive: keep `build/symbols/` alongside the exact APK outside Git. To symbolize a stack trace, use `flutter symbolize -i crash.txt -d build/symbols/app.android-arm64.symbols` (replace the symbols filename with the one produced for that build). Without symbols, Dart stack frames contain obfuscated names and are difficult to map to source.
- Generated launcher icon and native splash are in Android/iOS platform resources. Check the launcher icon and cold-start splash on a device, especially Android 12+.
- Real-phone installation, mobile-data launch, airplane mode, denied camera permission, rotation, About-screen values, GitHub Release, and screenshots remain **unverified**. Do not mark these checks complete until they are performed.

## Practice 15 — activities requiring real participants or personal details

- CV fields still needed: full name, city, email, GitHub, LinkedIn, education institution/program/year. `docs/cv_draft.md` contains only repository facts and placeholders.
- GitHub profile/repository review and release publication are not recorded here yet. A classmate’s 90-second profile review and feedback from two people must be gathered from those people; no feedback has been invented.
- Interview prompts and three story drafts are in `INTERVIEW.md`. The exact lecture question bank was not attached; compare against the slides. The bug/design/change stories need your confirmation before they are presented as personal experience.
- Timed warm-ups and the spoken group story need to be performed aloud. Record actual durations, where you stalled, the second warm-up time, and the five-answer recording notes here after doing them.
