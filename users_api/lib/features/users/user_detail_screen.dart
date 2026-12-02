import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _openLink(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (!context.mounted) return;

      if (!opened) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No app can open this')));
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the link')));
    }
  }

  Future<void> _copyToken(BuildContext context) async {
    final token = await SecureStore().readToken();

    if (!context.mounted) return;

    if (token == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No token found')));
      return;
    }

    await Clipboard.setData(ClipboardData(text: token));

    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Token copied to clipboard')));
  }

  @override
  Widget build(BuildContext context) {
    final website = user.website?.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('User Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(radius: 36, child: Icon(Icons.person, size: 40)),

          const SizedBox(height: 16),

          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 24),

          _item('ID', '${user.id}'),
          _item('Username', user.username),

          // Email
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(user.email),
            trailing: const Icon(Icons.open_in_new),
            onTap: user.email.isEmpty
                ? null
                : () async {
                    await _openLink(
                      context,
                      Uri(scheme: 'mailto', path: user.email),
                    );
                  },
          ),

          // Phone
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Phone'),
            subtitle: Text(user.phone),
            trailing: const Icon(Icons.open_in_new),
            onTap: user.phoneDigits.isEmpty
                ? null
                : () async {
                    await _openLink(
                      context,
                      Uri(scheme: 'tel', path: user.phoneDigits),
                    );
                  },
          ),

          _item('Phone digits', user.phoneDigits),

          // Website
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Website'),
            subtitle: Text(
              website == null || website.isEmpty ? 'Not provided' : website,
            ),
            trailing: const Icon(Icons.open_in_new),
            onTap: website == null || website.isEmpty
                ? null
                : () async {
                    final url = website.startsWith('https://')
                        ? website
                        : website.startsWith('http://')
                        ? website.replaceFirst('http://', 'https://')
                        : 'https://$website';

                    await _openLink(context, Uri.parse(url));
                  },
          ),

          const Divider(),

          _item('Street', user.address.street),
          _item('Suite', user.address.suite),
          _item('City', user.address.city),
          _item('Zipcode', user.address.zipcode),
          _item('Latitude', '${user.address.geo.lat}'),
          _item('Longitude', '${user.address.geo.lng}'),

          const Divider(),

          _item('Company', user.company.name),
          _item('Catch phrase', user.company.catchPhrase),

          if (kDebugMode) ...[
            const Divider(),
            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: () async {
                await _copyToken(context);
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy token to clipboard'),
            ),

            const SizedBox(height: 8),

            Text(
              'Debug mode only',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _item(String label, String value) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value.isEmpty ? 'Not provided' : value),
    );
  }
}
