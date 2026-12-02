# Practice 13 — Where Things Go

## Level 1
The project was already feature-first before this practice. The remaining test moves are committed separately when possible. The layer checker detects a forbidden HTTP import in users_screen.dart; the temporary import is removed immediately.

## Level 2
Without constructor injection, the arrange step `UsersModel(FakeUserRepository(fail: true))` cannot be written: the model chooses its own repository.
The real constructor is selected in main.dart. Demo mode: `flutter run --dart-define=DEMO=true` (sign in locally as usual). The fake is implemented in lib so demo builds can use it; test/fakes exports it.
The raw grep also matches the constructor declaration, not just its invocation.

## Level 4
An extracted widget can be const, has a separate rebuild scope, appears in DevTools, and can be tested independently. A helper method returning widgets does not create a widget boundary.

## Level 5 — observed stack trace

```text
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:9:37)
#1      new Address.fromJson (package:users_api/features/users/user.dart:40:16)
#2      new User.fromJson (package:users_api/features/users/user.dart:91:24)
#3      _BrokenRepository.getAll (file:///Users/aldiyarbahtiyaruly/Flutter/users_api/tool/trace_lat_test.dart:16:26)
<asynchronous suspension>
#4      UsersModel.load (package:users_api/features/users/users_model.dart:27:22)
<asynchronous suspension>
#5      main.<anonymous closure> (file:///Users/aldiyarbahtiyaruly/Flutter/users_api/tool/trace_lat_test.dart:25:7)
<asynchronous suspension>
#6      Declarer.test.<anonymous closure>.<anonymous closure> (package:test_api/src/backend/declarer.dart:253:15)
<asynchronous suspension>
#7      Declarer.test.<anonymous closure> (package:test_api/src/backend/declarer.dart:250:11)
<asynchronous suspension>
#8      Invoker._waitForOutstandingCallbacks.<anonymous closure> (package:test_api/src/backend/invoker.dart:318:9)
<asynchronous suspension>
```

- Message: type 'double' is not a subtype of type 'String' in type cast
- First application frame (line and column): `#0      new Geo.fromJson (package:users_api/features/users/user.dart:9:37)`
- Async path: <asynchronous suspension> → #4      UsersModel.load (package:users_api/features/users/users_model.dart:27:22) → <asynchronous suspension> → <asynchronous suspension> → <asynchronous suspension> → <asynchronous suspension> → <asynchronous suspension>
- Input: demo user id 1, address.geo.lat = -37.3159 (double instead of String).

Geo.fromJson correctly enforces the wire contract; the repository, not Geo, should translate invalid server data to a domain error.

# Practice 14 — Ship It

## Identity and version

The app ID is `kz.aldiyar.users`. In `1.0.1+2`, `1.0.1` is the human-readable
version and `2` is the machine-readable build number. Android and the store
use the build number to order updates, so each store upload needs a higher
number. The starting version was `1.0.0+1`. Manifest inspection verified
version name `1.0.1` and version code `2` in the ARM64 APK.

## Signing

The upload keystore is stored locally outside the checkout. The matching
`android/key.properties` is ignored by Git. An independent off-device
backup still needs to be made.

A person with the signing key and application ID could sign a build
that Android accepts as an update to a directly distributed installation.
With Play App Signing, Google holds the app-signing key and the developer
uses a separate upload key to authenticate uploads. The upload key can be
reset through Play Console.

If a private key is ever committed, rotate it and coordinate the history
rewrite with everyone using the repository. The commands are
`git filter-repo --path PATH --invert-paths` and
`git push --force --all` for rewritten branches. Rewrite and update
affected tags as well if they expose the file.

The APK uses APK Signature Scheme v2, so `keytool -printcert -jarfile` reports
`Not a signed jar file` for the APK. Android's verifier confirms the
signature. `keytool` reads the same certificate from the signed AAB.

```text
apksigner verify --verbose --print-certs app-arm64-v8a-release.apk
Verifies
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
V2 Signer: certificate DN: CN=Users Upload, O=Aldiyar Bakhtiyaruly, C=KZ
V2 Signer: certificate SHA-256 digest: d09543c1996263183f7a36440d4289695ebba7f8e00d690fd794288f300e5426
```

## Runtime configuration

Dart environment defines are compile-time values. SharedPreferences persists
a host chosen at runtime across debug launches. Release builds use the
compiled host and hide the developer override so testers cannot redirect a
distributed build. Changing the build host and changing the environment name
are independent. The demo sign-in token is local to this practice.

## Artifacts and symbols

| Artifact | Bytes |
| --- | ---: |
| ARM64 release APK | 18,123,289 |
| Universal debug APK | 163,040,362 |
| Release AAB | 52,769,035 |

The local project archive `releases/1.0.1+2/` contains the ARM64 APK and
the symbols produced by the same build. The release AAB is under
`build/app/outputs/bundle/release/`. An AAB is for store distribution or as
input to `bundletool`, and the APK is the installable artifact.

An obfuscated Dart trace may show instruction addresses and shortened
symbols. Use the symbols from the same build and ABI to recover names and
locations.

```sh
flutter symbolize -i crash.txt -d 'releases/1.0.1+2/symbols/app.android-arm64.symbols'
```

The Android emulator exited during startup and ADB showed no physical
device. Real-phone installation from the file, first launch over mobile
data, offline cache, camera denial, rotation and the About screenshot
remain pending.

# Practice 15 — Interview Day

## GitHub review

The signed-out public profile shows a display name and avatar. The pinned
projects did not include `flutter-dev` in the public review. The repository
was already public, with other Flutter practice projects at the root and
Users located in `users_api/`. The public repository had no description,
topics or release when reviewed.
[GitHub Release v1.0.1](https://github.com/aldiyarbakhtiyaruly/flutter-dev/releases/tag/v1.0.1)
has since been published with the signed ARM64 APK. The contribution graph returned 15
publicly visible active days between October 3 and December 3, 2026.
The repository landing page should take a reviewer directly to Users.

The timed personal review and classmate profile review still need to be
done. Record the three questions from the peer review here after that session.

## CV and rehearsal

The one-page CV is saved privately as `Aldiyar_Bakhtiyaruly_CV.pdf` in the
task outputs. It uses the supplied Almaty, KBTU, 2027 and LinkedIn details.
The two reader responses and the voice recording review are pending.
The lecture's complete question bank and slides were absent from the
assignment files. The practice set preserves the specified questions 10 and
14 and covers the project topics for the remaining questions. Stars can be
assigned after the timed paired rehearsal.

## Warm-ups and stories

The three runnable starting solutions are under `warmups/`. They were
checked with `flutter analyze`, and the form's validation test passed.
The student's twenty-minute attempts, the timed repeat of challenge two,
and the live story presentation still need to be done. Record measured
times and the point reached after each run. At minute eighteen, say what
works, state the edge case left, and choose one small change to verify.
