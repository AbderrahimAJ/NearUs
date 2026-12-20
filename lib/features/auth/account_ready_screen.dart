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
                Text('You’re in, $name!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                Text(
                  'Your NearUs account is ready. Find your people, send a private invitation, and choose when to share your location.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Open NearUs'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
