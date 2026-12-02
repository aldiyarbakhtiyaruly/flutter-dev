import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';

class UsersErrorView extends StatelessWidget {
  const UsersErrorView({super.key, required this.error, required this.onRetry});
  final ApiException error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final (icon, title, message, retry) = switch (error) {
      NoConnectionException() => (
        Icons.wifi_off,
        'No connection',
        'No internet connection and no saved data.',
        true,
      ),
      NotFoundException() => (
        Icons.search_off,
        'Not Found',
        'The requested resource was not found.',
        true,
      ),
      UnauthorizedException() => (
        Icons.lock_outline,
        'Unauthorized',
        'You do not have access.',
        true,
      ),
      ServerException(:final status) => (
        Icons.cloud_off,
        'Server Error',
        'Server returned status $status.',
        true,
      ),
      BadResponseException() => (
        Icons.error_outline,
        'Invalid Response',
        'The server returned unexpected data.',
        false,
      ),
    };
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
            if (retry) ...[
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
