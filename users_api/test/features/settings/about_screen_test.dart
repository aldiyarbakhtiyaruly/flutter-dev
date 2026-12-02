import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_api/core/env.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/fake_user_repository.dart';
import 'package:users_api/features/users/users_model.dart';

void main() {
  testWidgets('Settings opens About with package and build information', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    PackageInfo.setMockInitialValues(
      appName: 'Users',
      packageName: 'kz.aldiyar.users',
      version: '1.0.1',
      buildNumber: '2',
      buildSignature: '',
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(
              SharedPreferencesAsync(),
              dark: false,
              city: null,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => UsersModel(FakeUserRepository()),
          ),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.ensureVisible(find.text('About'));
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();

    expect(find.text('Version 1.0.1 (2)'), findsOneWidget);
    expect(find.text('Build mode: debug'), findsOneWidget);
    expect(find.text(Env.name), findsOneWidget);
    expect(find.text(Env.host), findsOneWidget);
    expect(find.text('Open-source licenses'), findsOneWidget);
  });
}
