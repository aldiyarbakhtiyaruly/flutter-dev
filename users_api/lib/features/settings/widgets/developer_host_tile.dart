import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/env.dart';
import '../settings_model.dart';

class DeveloperHostTile extends StatelessWidget {
  const DeveloperHostTile({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return ListTile(
      leading: const Icon(Icons.dns_outlined),
      title: const Text('Developer: API host'),
      subtitle: Text(settings.debugHost ?? Env.host),
      onTap: () async {
        final value = await showDialog<String>(
          context: context,
          builder: (_) => _HostDialog(initialValue: settings.debugHost ?? ''),
        );
        if (value == null || !context.mounted) return;

        try {
          await settings.setDebugHost(value.isEmpty ? null : value);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Host saved. Refresh the users list to reload.'),
            ),
          );
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not save the API host.')),
          );
        }
      },
    );
  }
}

class _HostDialog extends StatefulWidget {
  const _HostDialog({required this.initialValue});

  final String initialValue;

  @override
  State<_HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<_HostDialog> {
  final _form = GlobalKey<FormState>();
  late final _host = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final host = value?.trim() ?? '';
    if (host.isEmpty) return null;
    final uri = Uri.tryParse('https://$host');
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        !RegExp(r'^(?:[a-zA-Z0-9.-]+|\[[0-9a-fA-F:]+\])(?::[0-9]+)?$')
            .hasMatch(host) ||
        (uri.hasPort && (uri.port < 1 || uri.port > 65535))) {
      return 'Enter a hostname and optional port.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Developer: API host'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _host,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          hintText: Env.host,
          helperText: 'Leave blank to use the build host.',
        ),
        validator: _validate,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(context, _host.text.trim());
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
