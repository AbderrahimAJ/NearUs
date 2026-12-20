import 'package:flutter/material.dart';

Future<void> showPrivacySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _PrivacySheet(),
  );
}

class _PrivacySheet extends StatelessWidget {
  const _PrivacySheet();

  static const List<(IconData, String, String)> _items = [
    (
      Icons.how_to_reg_outlined,
      'Only people you approve',
      'Your location is visible only to connections you have accepted. '
          'Nobody can find or follow you without your invitation code.',
    ),
    (
      Icons.pause_circle_outline,
      'Pause or revoke any time',
      'Pausing stops new coordinates from being sent straight away. '
          'Removing a connection ends their access.',
    ),
    (
      Icons.history_toggle_off,
      'No location history',
      'NearUs keeps only your most recent location, not a trail of your '
          'movements.',
    ),
    (
      Icons.schedule,
      'Honest about freshness',
      'Each location shows when it was last updated and is never passed off '
          'as live when it is not.',
    ),
    (
      Icons.battery_charging_full,
      'Background sharing is optional',
      'It is requested only when needed, with an explanation, and Android '
          'shows a notification while it runs.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Your location, your rules',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'How NearUs is designed to protect you.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            for (final item in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.$1, color: scheme.primary, size: 24),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.$2, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            item.$3,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
