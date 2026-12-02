import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users API'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: model.loading ? null : model.load,
            icon: const Icon(Icons.refresh),
          ),

          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              );
            },
          ),

          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),

      body: model.loading && model.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : switch (model.error) {
              null => _buildUserList(context, model),

              NoConnectionException() => _ErrorView(
                icon: Icons.wifi_off,
                title: 'Offline',
                message: 'No internet connection and no saved data.',
                onRetry: model.load,
              ),

              NotFoundException() => _ErrorView(
                icon: Icons.search_off,
                title: 'Not Found',
                message: 'The requested resource was not found.',
                onRetry: model.load,
              ),

              UnauthorizedException() => _ErrorView(
                icon: Icons.lock_outline,
                title: 'Unauthorized',
                message: 'You do not have access.',
                onRetry: model.load,
              ),

              ServerException(:final status) => _ErrorView(
                icon: Icons.cloud_off,
                title: 'Server Error',
                message: 'Server returned status $status.',
                onRetry: model.load,
              ),

              BadResponseException() => const _ErrorView(
                icon: Icons.error_outline,
                title: 'Invalid Response',
                message: 'The server returned unexpected data.',
              ),
            },

      floatingActionButton:
          model.loading || model.error != null || model.fromCache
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

  Widget _buildUserList(BuildContext context, UsersModel model) {
    final settings = context.watch<SettingsModel>();
    final city = settings.city;

    final filteredUsers = model.items.where((user) {
      return city == null || user.address.city == city;
    }).toList();

    return Column(
      children: [
        if (model.fromCache)
          MaterialBanner(
            leading: const Icon(Icons.wifi_off),
            content: const Text('Saved data · no connection'),
            backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
            actions: [
              TextButton(
                onPressed: model.loading ? null : model.load,
                child: const Text('Retry'),
              ),
            ],
          ),

        if (model.loading) const LinearProgressIndicator(),

        if (city != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: InputChip(
              avatar: const Icon(Icons.location_city),
              label: Text(city),
              onDeleted: () async {
                await settings.setCity(null);
              },
            ),
          ),

        Expanded(
          child: filteredUsers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_outline, size: 64),

                      const SizedBox(height: 16),

                      const Text('No users found'),

                      const SizedBox(height: 12),

                      if (city != null)
                        TextButton(
                          onPressed: () async {
                            await settings.setCity(null);
                          },
                          child: const Text('Clear city filter'),
                        ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: model.load,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.only(top: 8, bottom: 96),

                    itemCount: filteredUsers.length,

                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 72),

                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];

                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(
                            user.name.isEmpty
                                ? '?'
                                : user.name[0].toUpperCase(),
                          ),
                        ),

                        title: Text(user.name),

                        subtitle: Text('${user.email}\n${user.address.city}'),

                        isThreeLine: true,

                        trailing: const Icon(Icons.chevron_right),

                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => UserDetailScreen(user: user),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 70, color: Theme.of(context).colorScheme.error),

            const SizedBox(height: 16),

            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(message, textAlign: TextAlign.center),

            if (onRetry != null) ...[
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
