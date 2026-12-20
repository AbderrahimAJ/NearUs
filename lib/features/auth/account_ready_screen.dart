import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/nearus_mark.dart';

class AccountReadyScreen extends StatelessWidget {
  const AccountReadyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    final data = extra is Map ? extra : const {};
    final name = data['name'] as String? ?? 'friend';
    final id = data['id'] as String? ?? '';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const NearUsLogo(markWidth: 112),
                const SizedBox(height: 28),
                Text(
                  'You’re in, $name!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'Your anonymous NearUs account is ready. Next, we’ll add '
                  'private invitations so you can connect with someone.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (id.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SelectableText(
                    'Testing account ID\n$id',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () => context.go('/welcome'),
                  child: const Text('Back to welcome'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
