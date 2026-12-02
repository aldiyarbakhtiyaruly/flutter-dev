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
