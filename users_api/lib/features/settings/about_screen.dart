import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    final debugHost = kDebugMode
        ? context.select((SettingsModel settings) => settings.debugHost)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          FutureBuilder<PackageInfo>(
            future: _info,
            builder: (context, snapshot) => ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(switch (snapshot) {
                AsyncSnapshot(data: final PackageInfo info) =>
                  'Version ${info.version} (${info.buildNumber})',
                AsyncSnapshot(hasError: true) => 'Version unavailable',
                _ => 'Loading version…',
              }),
              subtitle: const Text('Build mode: $_mode'),
            ),
          ),
          const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
          const ListTile(title: Text('API host'), subtitle: Text(Env.host)),
          if (debugHost != null)
            ListTile(
              title: const Text('Debug API override'),
              subtitle: Text(debugHost),
            ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Open-source licenses'),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Users'),
          ),
        ],
      ),
    );
  }
}
