# Users — a Flutter REST client

Browse a sample user directory, filter by city, and reopen the last loaded list when the network is unavailable.

| Demo directory | Connection error |
| --- | --- |
| <img src="docs/list.png" alt="Users directory with two demo users" width="255"> | <img src="docs/offline.png" alt="No connection with a Retry button" width="255"> |

Both images show the app rendered with deterministic test data.

## Run it

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter run --dart-define-from-file=env/prod.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

For demo sign-in, enter an example email and any example password of at least
eight characters. Demo mode loads two local users without reaching the API.
To try a staging failure, use
`flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid`.
Settings → About shows the build identity and opens the license page. In debug
builds the developer tile can store an HTTPS host override. Refresh the list
after changing the host to request new data.

Download the signed Android ARM64 APK for version `1.0.1+2` from
[GitHub Release v1.0.1](https://github.com/aldiyarbakhtiyaruly/flutter-dev/releases/tag/v1.0.1).

## Architecture

- `lib/features/` groups Users, Auth, Settings and Profile by feature.
- `lib/core/api/` builds HTTPS requests, sets a 10-second timeout and maps failures to the sealed `ApiException` hierarchy.
- `main.dart` injects HTTP or fake repositories into the users feature, and views observe `ChangeNotifier` models through Provider.
- SharedPreferences stores settings, Secure Storage stores the demo token, and a JSON file stores the last successful directory response.
- `flutter test` runs 14 model, parsing, error-mapping and widget tests.

## Team

| Area | Owner | Reviewer |
| --- | --- | --- |
| Users app and release | Aldiyar Bakhtiyaruly | Peer review pending |

## Android packaging

Create the upload keystore outside the repository. Set `storeFile`,
`storePassword`, `keyAlias` and `keyPassword` in the ignored file
`android/key.properties` before running a release build. Use the same signing
key for subsequent sideloaded updates. See the
[Flutter Android release guide](https://docs.flutter.dev/deployment/android).

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

Archive the ARM64 APK with the symbols from the same build. Keep the archive
and the signing files outside Git.

## Release checklist

- [x] Application ID and display name verified (`aapt2 dump badging`).
- [x] Version name and build number verified (`1.0.1`, `2`).
- [x] Upload key signs the APK (`apksigner verify`).
- [ ] Signing key and credentials backed up off this Mac.
- [x] Signing files ignored and absent from history (`git check-ignore`, `git log`).
- [x] Production defines and fake mode configured (`env/prod.json`, `Env.useFakes`).
- [x] About and license entry verified in a widget test (`about_screen_test.dart`).
- [x] Adaptive icon and Android 12 splash resources generated (`mipmap-anydpi-v26`, `values-v31`).
- [x] Internet permission verified in the release APK (`aapt2 dump badging`).
- [x] Code checks passed (see below).
- [x] Obfuscated ARM64 build archived with matching symbols (`releases/1.0.1+2/`).
- [x] Signed Android App Bundle built (`app-release.aab`).
- [ ] File install on a real phone, mobile data, airplane-mode cache, camera denial, rotation and About screenshot.
- [x] GitHub Release with the signed ARM64 APK ([v1.0.1](https://github.com/aldiyarbakhtiyaruly/flutter-dev/releases/tag/v1.0.1)).
- [ ] Release-page screenshot.

## Interview preparation

See [INTERVIEW.md](INTERVIEW.md), [warm-up projects](warmups/README.md) and
[NOTES.md](NOTES.md).

## Quality checks

```text
$ flutter analyze
No issues found!
$ dart format .
Formatted 39 files (0 changed).
$ flutter test
+14: All tests passed!
$ tool/check_layers.sh
```
