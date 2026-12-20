import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';

enum AuthMode { signUp, login }

/// Placeholder for the sign-up and login screens.
///
/// It is deliberately honest: authentication is not built yet, and it says so
/// instead of showing a form that does nothing.
class AuthPendingScreen extends StatelessWidget {
  const AuthPendingScreen({super.key, required this.mode});

  final AuthMode mode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSignUp = mode == AuthMode.signUp;
    final backendReady = AppConfig.isBackendConfigured;

    return Scaffold(
      appBar: AppBar(title: Text(isSignUp ? 'Create account' : 'Log in')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Pending', style: theme.textTheme.labelLarge),
              ),
              const SizedBox(height: 20),
              Text(
                isSignUp
                    ? 'Accounts are not available yet'
                    : 'Logging in is not available yet',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Email sign-up, login and password reset arrive in the next '
                'update, once NearUs is connected to its backend. Nothing you '
                'type here would be saved, so there is no form yet.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Icon(
                    backendReady ? Icons.cloud_done_outlined : Icons.cloud_off,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      backendReady
                          ? 'Backend credentials found in this build.'
                          : 'Backend not configured in this build.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
