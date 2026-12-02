# Practice 13 — Where Things Go

## Level 1
The project was already feature-first before this practice. The remaining test moves are committed separately when possible. The layer checker detects a forbidden HTTP import in users_screen.dart; the temporary import is removed immediately.

## Level 2
Without constructor injection, the arrange step `UsersModel(FakeUserRepository(fail: true))` cannot be written: the model chooses its own repository.
The real constructor is selected in main.dart. Demo mode: `flutter run --dart-define=DEMO=true` (sign in locally as usual). The fake is implemented in lib so demo builds can use it; test/fakes exports it.
The raw grep also matches the constructor declaration, not just its invocation.

## Level 4
An extracted widget can be const, has a separate rebuild scope, appears in DevTools, and can be tested independently. A helper method returning widgets does not create a widget boundary.
