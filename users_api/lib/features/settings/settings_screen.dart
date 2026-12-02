import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';
import 'widgets/developer_host_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>();

    final cities =
        users.items
            .map((user) => user.address.city)
            .where((city) => city.trim().isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    final selectedCity = cities.contains(settings.city) ? settings.city : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _screenChildren(context, settings, cities, selectedCity),
      ),
    );
  }

  List<Widget> _screenChildren(
    BuildContext context,
    SettingsModel settings,
    List<String> cities,
    String? selectedCity,
  ) => [
    SwitchListTile(
      title: const Text('Dark mode'),
      subtitle: const Text('Enable dark theme'),
      secondary: const Icon(Icons.dark_mode),
      value: settings.dark,
      onChanged: (value) async {
        await settings.setDark(value);
      },
    ),

    const Divider(),
    const SizedBox(height: 16),

    DropdownButtonFormField<String>(
      key: ValueKey(selectedCity),
      initialValue: selectedCity,
      decoration: const InputDecoration(
        labelText: 'City filter',
        prefixIcon: Icon(Icons.location_city),
      ),
      hint: const Text('All cities'),
      items: [
        for (final city in cities)
          DropdownMenuItem<String>(value: city, child: Text(city)),
      ],
      onChanged: (value) async {
        await settings.setCity(value);
      },
    ),

    const SizedBox(height: 12),

    OutlinedButton.icon(
      onPressed: () async {
        await settings.setCity(null);
      },
      icon: const Icon(Icons.filter_alt_off),
      label: const Text('Clear city filter'),
    ),

    const SizedBox(height: 24),
    const Divider(),

    ListTile(
      leading: const Icon(Icons.info_outline),
      title: const Text('About'),
      onTap: () async {
        await Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));
      },
    ),
    if (kDebugMode) const DeveloperHostTile(),

    ListTile(
      leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
      title: Text(
        'Sign out',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
      subtitle: const Text('Sign out of your account'),
      onTap: () async {
        final auth = context.read<AuthModel>();

        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Sign out?'),
            content: const Text('Are you sure you want to sign out?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        );

        if (confirmed != true || !context.mounted) {
          return;
        }

        try {
          await auth.logout();

          if (!context.mounted) return;

          Navigator.of(context).popUntil((route) => route.isFirst);
        } catch (_) {
          if (!context.mounted) return;

          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Sign out failed')));
        }
      },
    ),
  ];
}
