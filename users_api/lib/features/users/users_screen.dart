import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/users_header.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final error = model.error;
    return Scaffold(
      appBar: UsersHeader(onRefresh: model.loading ? null : model.load),
      body: model.loading && model.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? UsersErrorView(error: error, onRetry: model.load)
          : Consumer<SettingsModel>(
              builder: (context, settings, child) => UsersList(
                items: model.items,
                loading: model.loading,
                fromCache: model.fromCache,
                city: settings.city,
                onRetry: model.load,
                onClear: () async {
                  await settings.setCity(null);
                },
              ),
            ),
      floatingActionButton: model.loading || error != null || model.fromCache
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NewUserScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('New user'),
            ),
    );
  }
}
