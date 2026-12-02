import 'package:flutter/material.dart';

import '../user.dart';
import 'city_filter.dart';
import 'empty_users_view.dart';
import 'offline_banner.dart';
import 'user_tile.dart';

class UsersList extends StatelessWidget {
  const UsersList({
    super.key,
    required this.items,
    required this.loading,
    required this.fromCache,
    required this.city,
    required this.onRetry,
    required this.onClear,
  });
  final List<User> items;
  final bool loading;
  final bool fromCache;
  final String? city;
  final Future<void> Function() onRetry;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) {
    final filtered = items
        .where((user) => city == null || user.address.city == city)
        .toList();
    return Column(
      children: [
        if (fromCache) OfflineBanner(onRetry: loading ? null : onRetry),
        if (loading) const LinearProgressIndicator(),
        if (city case final value?) CityFilter(city: value, onClear: onClear),
        Expanded(
          child: filtered.isEmpty
              ? EmptyUsersView(onClear: city == null ? null : onClear)
              : RefreshIndicator(
                  onRefresh: onRetry,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 8, bottom: 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 72),
                    itemBuilder: (_, index) => UserTile(user: filtered[index]),
                  ),
                ),
        ),
      ],
    );
  }
}
