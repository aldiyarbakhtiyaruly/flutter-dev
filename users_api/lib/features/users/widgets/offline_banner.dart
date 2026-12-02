import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onRetry});
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => MaterialBanner(
    leading: const Icon(Icons.wifi_off),
    content: const Text('Saved data · no connection'),
    backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
    actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
  );
}
