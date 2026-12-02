import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Users screen renders', (tester) async {
    final secureStore = SecureStore();

    final client = MockClient((request) async {
      return http.Response('[]', 200);
    });

    final api = ApiClient(client, secureStore);

    final model = UsersModel(UserRepository(api));

    final settings = SettingsModel(
      SharedPreferencesAsync(),
      dark: false,
      city: null,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UsersModel>.value(value: model),
          ChangeNotifierProvider<SettingsModel>.value(value: settings),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );

    expect(find.text('Users API'), findsOneWidget);
    expect(find.text('New user'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());

    model.dispose();
    settings.dispose();
    api.dispose();
  });
}
