import 'package:flutter/material.dart';

class EmptyUsersView extends StatelessWidget {
  const EmptyUsersView({super.key, this.onClear});
  final VoidCallback? onClear;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.people_outline, size: 64),
        const SizedBox(height: 16),
        const Text('No users found'),
        const SizedBox(height: 12),
        if (onClear != null)
          TextButton(
            onPressed: onClear,
            child: const Text('Clear city filter'),
          ),
      ],
    ),
  );
}
