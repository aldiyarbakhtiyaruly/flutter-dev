
## Level 2 — JSON Model Tests

- Valid JSON: To be tested
- fromJson/toJson round-trip: To be tested
- Invalid ID type: Expected TypeError
- Invalid latitude type: Expected TypeError
- Nullable website: To be tested

## Level 3 — Repository Tests

- GET /users: Expected 10 users
- GET /users/999: Expected NotFoundException
- POST /users: Expected 201 with ID 11
- API timeout: 10 seconds
- HTTP imports: Only api_client.dart and user_repository.dart

## Level 4 — UI Tests

- User list loads: Not tested
- User details open: Not tested
- Pull-to-refresh works: Not tested
- Offline screen appears: Not tested
- Retry works: Not tested

## Level 5 — Network Tests

| Test | Expected | Actual time | Result |
|---|---|---|---|
| Airplane mode | Fast offline error | TBD | Not tested |
| Dead Wi-Fi | Timeout around 10 s | TBD | Not tested |
| Retry | Users reload | TBD | Not tested |
| POST from form | HTTP 201 | TBD | Not tested |
| Double Save | One POST request | TBD | Not tested |

## Screenshots

- screenshot_timeout.png — Pending
- screenshot_200.png — Pending

## Final Validation

- flutter analyze: Pending
- flutter test: Pending
- dart format .: Pending


# Practice 12 — Survive a Restart

## Level 1 — Package Evaluation

1. shared_preferences: Published by flutter.dev, version 2.5.6, supports six platforms and provides persistent key-value storage.

2. flutter_secure_storage: Published by steenbakker.dev, version 11.2.0, supports six platforms and provides secure storage for sensitive data.

3. path_provider: Published by flutter.dev, version 2.1.6, supports five platforms and provides access to application directories.

4. image_picker: Published by flutter.dev, version 1.2.4, supports six platforms and allows users to select images.

5. permission_handler: Published by Baseflow, version 13.0.2, provides APIs for requesting and checking permissions.

6. url_launcher: Published by flutter.dev, version 6.3.3, supports six platforms and opens external URLs.

## Caret Version Constraints

The constraint ^1.2.0 accepts versions from 1.2.0
up to, but not including, 2.0.0.

Accepted: 1.2.0, 1.2.1, 1.3.0, 1.9.0.
Rejected: 1.1.9, 2.0.0, 3.0.0.

## Why commit pubspec.lock?

The pubspec.lock file stores the exact resolved
dependency versions. It helps developers use
consistent dependencies and reproducible builds.

## Dependency Conflict Experiment

I changed the http dependency from ^1.6.0 to 1.2.0
and ran flutter pub get.

The dependency resolution failed because http 1.2.0
and permission_handler 13.0.2 require incompatible
versions of the web package.

This experiment demonstrates why dependency constraints
and package compatibility are important.

I restored http: ^1.6.0 to resolve the conflict.



# Practice 12 — Survive a Restart

## Level 1 — Package Evaluation

- shared_preferences 2.5.6: Published by flutter.dev,
  released in October 2026, supports six platforms
  and provides persistent key-value storage.

- flutter_secure_storage 11.2.0: Published by
  steenbakker.dev, released approximately in
  September 2026, supports six platforms and
  provides secure storage for sensitive data.

- path_provider 2.1.6: Published by flutter.dev,
  released approximately in June 2026, supports
  five platforms and provides application directories.

- image_picker 1.2.4: Published by flutter.dev,
  released in October 2026, supports six platforms
  and provides camera and gallery access.

- permission_handler 13.0.2: Published by
  baseflow.com, released approximately in
  September 2026, supports four platforms and
  manages runtime permissions.

- url_launcher 6.3.3: Published by flutter.dev,
  released in October 2026, supports six platforms
  and opens external applications.

### Caret Version Constraints

The constraint ^1.2.0 accepts versions from
1.2.0 up to, but not including, 2.0.0.

Accepted: 1.2.0, 1.2.1, 1.3.0, 1.9.0.
Rejected: 1.1.9, 2.0.0, 3.0.0.

### Why commit pubspec.lock?

The lock file stores exact resolved dependency
versions and helps reproduce consistent builds.

### Dependency Conflict

Changing http to 1.2.0 caused a dependency conflict
with permission_handler 13.0.2 because both packages
require incompatible versions of the web package.

The http constraint was restored to ^1.6.0.

## Level 2 — Persistent Settings

Dark mode and the selected city are stored using
SharedPreferencesAsync.

Settings are loaded in main() before runApp().
This prevents a flash of the incorrect theme.

notifyListeners() is called before writing settings
to disk so that the interface updates immediately.

## Level 3 — Secure Storage

The application implements a fake login system.

Passwords must contain at least eight characters.
A test token is generated and saved using
flutter_secure_storage.

ApiClient automatically adds the Authorization
Bearer header to HTTP requests.

Signing out deletes the stored token.

SharedPreferences is not suitable for sensitive
tokens because preferences are not encrypted secrets.
Depending on platform configuration, backups or
privileged device access may expose them.

On iOS, Keychain data may survive app uninstall.
On Android, removing the screen lock may invalidate
authentication-bound security keys.

The debug-only Copy Token button is not included
in release builds.

## Level 4 — Offline Cache

UsersCache stores users.json in the application
Documents directory using path_provider.

When the network is available, the repository
downloads and saves fresh data.

When the network is unavailable, the repository
attempts to load the last saved list.

The application displays a banner:

Saved data · no connection · Retry

If no cached data exists, the application displays
an Offline screen.

Temporary directories are not suitable for
persistent data because the system may clear them.

## Level 5 — Profile and Permissions

The Profile screen allows the user to select
a picture from the gallery or take a photo.

Camera permission is requested when the user
presses the Take photo button.

Permission statuses:

- granted: open the camera.
- denied: show an explanation.
- permanentlyDenied: show a settings dialog.
- restricted: explain the system restriction.
- limited/provisional: handle without crashing.

On iOS, after a user denies camera permission,
the system normally does not request it again.
The user must enable it in Settings.

The additional Photos permission state is Limited.

ImagePicker returns null when the user cancels.

The selected photo is saved in Documents as
avatar.jpg and its path is stored in preferences.

## URL Launcher

The application supports:

- mailto: for email.
- tel: for phone calls.
- https: for websites.

The launchUrl result is checked and failures
are handled with a SnackBar.

A URL without a scheme may fail to open.
Adding https:// creates a valid web URL.

## Android Build Configuration

The permission_handler_android package requires
Android SDK 37.

The Android SDK and Gradle configuration were
updated to resolve the build failure.

The application successfully built and launched
on the Android emulator.

## Conclusion

This practice demonstrates persistent settings,
secure authentication storage, offline caching,
device permissions and external application links.
