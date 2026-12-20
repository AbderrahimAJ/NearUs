import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/router/app_router.dart';
import 'anonymous_auth_repository.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    if (name.isEmpty || name.length > 32) {
      setState(() => _error = 'Enter a name between 1 and 32 characters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await ref
          .read(anonymousAuthRepositoryProvider)
          .createOrRestoreProfile(name);
      if (!mounted) return;
      context.go(AppRoutes.accountReady, extra: {'name': name, 'id': id});
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backendReady =
        AppConfig.isBackendConfigured &&
        ref.watch(supabaseClientProvider) != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Your NearUs profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 20),
            Text(
              'What should we call you?',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'We create a private anonymous account in the background. '
              'No email address or password is needed.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            TextField(
              controller: _nameController,
              autofocus: true,
              maxLength: 32,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _continue(),
              decoration: const InputDecoration(
                labelText: 'Your name',
                hintText: 'e.g. Alex',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            if (!backendReady) ...[
              const SizedBox(height: 8),
              const _BackendNotice(),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy || !backendReady ? null : _continue,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create my account'),
            ),
            const SizedBox(height: 12),
            Text(
              'Early access: if you uninstall the app or clear its data, '
              'this anonymous account may not be recoverable.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _BackendNotice extends StatelessWidget {
  const _BackendNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Backend not configured. Add the Supabase project URL and public '
        'anon key to this build after creating your free project.',
      ),
    );
  }
}
