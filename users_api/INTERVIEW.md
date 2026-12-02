# Flutter interview practice

These questions use the topics and numbering visible in Practice 15. Compare
the remaining questions with the lecture bank before the paired rehearsal.
Mark an answer with ★ after a timed round if it runs over 40 seconds or
starts with “it depends.”

## Twenty questions

### 1. What is a widget?

A widget is an immutable description of part of the interface. In
`lib/features/users/widgets/user_tile.dart`, a user tile describes how one
user appears in the list. Flutter can update an existing element when the
new widget has the same runtime type and key.

### 2. When do you use a StatefulWidget?

A StatefulWidget pairs an immutable configuration with a State object that
can hold mutable UI state. In `lib/features/auth/login_screen.dart`, the
state owns text controllers and stores whether the password is visible.
Flutter keeps that State across compatible rebuilds and calls dispose when it
permanently removes the element.

### 3. Why use const widgets?

A const constructor lets Dart create a canonical widget instance with
compile-time arguments. In `lib/features/users/users_screen.dart`, the
loading indicator is a const leaf. Reusing the same instance can let Flutter
skip updating that child when its parent rebuilds.

### 4. What is BuildContext?

BuildContext identifies a widget's location in the element tree. In
`lib/features/settings/settings_screen.dart`, the context locates the
current Navigator and the AuthModel provided above the route. An inherited
value is visible only from a context below the provider in the tree.

### 5. Why check mounted after await?

Mounted says whether a State or its context still belongs to the widget
tree. In `lib/features/auth/login_screen.dart`, the error path checks
mounted after the asynchronous login before showing a SnackBar. A user can
leave the screen while login is pending, and the continuation can still run
after the route is gone.

### 6. What are Future and async/await?

A Future represents one result or error that will arrive later. In
`lib/core/api/api_client.dart`, GET awaits the HTTP response before checking
its status. A timeout completes the wrapper Future with an error while the
underlying operation can still finish later.

### 7. When would you use a Stream?

A Stream delivers a sequence of asynchronous events over time. In
`lib/features/users/user_repository.dart`, getAll uses a Future because
each call returns one directory snapshot. A live feed would use a Stream
and the owner of a manual subscription would cancel it during disposal.

### 8. What does ChangeNotifier do?

ChangeNotifier lets an object signal that listeners should read its updated
state. In `lib/features/users/users_model.dart`, the model notifies before
starting a load and after loading, items and error are settled. The callback
carries no state payload, so a listener reads the current fields from the model.

### 9. What does Provider solve?

Provider exposes an object to descendants and can manage its lifetime. In
`lib/main.dart`, MultiProvider supplies settings and authentication near the
root of the app. ChangeNotifierProvider with create owns the notifier,
while a test using .value supplies an existing instance it owns.

### 10. How do watch, read and select differ?

In Provider, watch subscribes to the object, read retrieves it once, and
select subscribes to a chosen projection. In
`lib/features/settings/about_screen.dart`, select watches the debug host,
and `lib/features/settings/settings_screen.dart` uses read inside a sign-out
callback. Selecting an unchanged field limits rebuilds when other fields
notify on the same model.

### 11. Why inject the repository?

Constructor injection supplies a dependency through the caller. In
`lib/features/users/users_model.dart`, UsersModel accepts a UserRepository,
and its tests pass a deterministic fake. The composition root can select an
HTTP or fake implementation without changing model behavior.

### 12. What role does the repository play?

A repository presents data operations in the vocabulary of the feature.
In `lib/features/users/user_repository.dart`, getAll fetches and parses
users, saves the result, and uses the cache on a connection error. The
fromCache field lets the UI explain the source without opening a file.

### 13. How do you handle HTTP failures?

HTTP status codes separate successful responses from categories of client
and server failures. In `lib/core/api/api_client.dart`, 404 becomes
NotFoundException, while a socket or timeout issue becomes
NoConnectionException. Injecting http.Client lets a MockClient test status
and transport paths without reaching a server.

### 14. What is the difference between JSON int and double in Dart?

A number decoded from JSON can be an int or a double, and JSON strings
decode as String. In `lib/features/users/user.dart`, Geo expects latitude
as a string on the wire and parses it to the double used by the app. For an
API that promises either numeric representation, reading num and calling
toDouble accepts both, while this API's latitude contract requires a string.

### 15. When would you use preferences, secure storage and a file cache?

Preferences store small settings, secure storage holds sensitive values,
and a file can hold a larger snapshot. In
`lib/features/settings/settings_model.dart`, preferences hold the city and
theme, while `lib/core/storage/secure_store.dart` and
`lib/features/users/users_cache.dart` handle the demo token and user data.
The cache retains the production file name and separates data fetched from
other hosts.

### 16. How are unit and widget tests different?

A unit test isolates logic, while a widget test builds a widget tree and
exercises the interface. In `test/features/users/users_model_test.dart`,
the fake tests the load outcome, and
`test/features/users/users_screen_test.dart` taps Retry and pumps a frame.
The test can assert transient loading with pump before a later frame
displays the response.

### 17. How do you validate a Flutter form?

A Form runs field validators through FormState and aggregates their
results. In `lib/features/auth/login_screen.dart`, the global form key
lets the submit handler validate the email and password before login.
Controllers belong to State so rebuilding keeps the input and disposal
releases the listeners.

### 18. When do Android permissions matter?

A manifest declares the capabilities the app uses, and dangerous permissions
can also require approval at runtime. In
`android/app/src/main/AndroidManifest.xml`, Internet and camera are both
declared, and `lib/features/profile/profile_screen.dart` handles camera
permission before taking a photo. Internet access has no runtime prompt,
while denial of camera access is a normal branch the app must handle.

### 19. How do you configure different builds?

A Dart define supplies a compile-time value to the app. In
`lib/core/env.dart`, the environment, API host and fake-repository flag are
read once as constants. The debug host override in
`lib/features/settings/settings_model.dart` lives in preferences because
that value can change at runtime.

### 20. What are the Android version name and version code?

Version name is the label people read, and version code is the integer used
to order Android updates. In `pubspec.yaml`, `1.0.1+2` supplies both
values to `android/app/build.gradle.kts`, and
`lib/features/settings/about_screen.dart` reads them from the installed
package. Update compatibility also depends on keeping the package identity
and using the correct signing key.

## Stories

### Bug story

**Symptom.** The malformed fixture crashed when a single user's latitude
arrived as a number. **First lead.** The loading screen is where the symptom
shows up, so the first tempting change is to catch the error in the UI.
**What found it.** The stack in `NOTES.md` points to `Geo.fromJson` and the
number in `address.geo.lat`. **Fix.** Keep the wire contract at the parsing
boundary, then translate the failure to BadResponseException in the
repository and show the standard error state. **Habit.** Capture the input
and the first application frame, then reproduce the failure before changing
the behavior.

### Design decision

ApiClient takes an http.Client in its constructor. It could create its own
client, which would make the call site shorter. That would couple normal
construction to the real transport and make it harder to force a particular
status or a socket failure. Constructor injection lets the same code run
through MockClient in the tests, while main still chooses the real client
for the app.

### What I would change

I would start with the repository contract and a fake before connecting the
first screen to live data. I would exercise loading, empty, offline and
success states through that fake, then wire the HTTP implementation in main.
That order would expose UI assumptions early and give the demo and tests the
same set of predictable inputs.
