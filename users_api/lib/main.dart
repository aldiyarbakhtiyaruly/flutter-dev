import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';

import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';

import 'features/settings/settings_model.dart';

import 'features/users/user_repository.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();

  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');

  final secureStore = SecureStore();
  final token = await secureStore.readToken();

  final api = ApiClient(ApiClient.newClient(), secureStore);

  final UserRepository repo = const bool.fromEnvironment('DEMO')
      ? FakeUserRepository()
      : HttpUserRepository(api);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(prefs, dark: dark, city: city),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(secureStore, token)),
      ],
      child: MyApp(repo: repo),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repo});

  final UserRepository repo;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();

    return MaterialApp(
      key: ValueKey(auth.signedIn),

      title: 'Users API',
      debugShowCheckedModeBanner: false,

      themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),

      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),

      builder: (context, child) {
        if (!auth.signedIn) {
          return child ?? const SizedBox.shrink();
        }

        return ChangeNotifierProvider(
          create: (_) => UsersModel(repo)..load(),
          child: child,
        );
      },

      home: auth.signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
