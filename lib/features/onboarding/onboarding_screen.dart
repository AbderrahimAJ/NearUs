import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/brand.dart';
import 'onboarding_controller.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.body,
    required this.coralAccent,
    this.points = const [],
  });

  final IconData icon;
  final String title;
  final String body;
  final bool coralAccent;
  final List<String> points;
}

const List<_OnboardingPage> _pages = [
  _OnboardingPage(
    icon: Icons.public,
    title: 'Closer, whatever the distance',
    body:
        'See where the people you care about are, and exactly how far apart '
        'you are, in kilometres or miles.',
    coralAccent: true,
  ),
  _OnboardingPage(
    icon: Icons.vpn_key_outlined,
    title: 'Connect with a private code',
    body:
        'Create an invitation code and share it with someone you trust. '
        'Nothing is shared until they accept, and you can connect with more '
        'than one person.',
    coralAccent: false,
  ),
  _OnboardingPage(
    icon: Icons.pause_circle_outline,
    title: 'You stay in control',
    body:
        'Pause sharing in one tap, or remove a connection to cut off access '
        'for good. Only people you approve can ever see your location.',
    coralAccent: true,
  ),
  _OnboardingPage(
    icon: Icons.lock_outline,
    title: 'Private by design',
    body: 'This is how NearUs is built to treat your data:',
    coralAccent: false,
    points: [
      'Only your latest location is kept, never a trail of where you have been.',
      'Every location shows when it was last updated.',
      'Messages can be read only by the two people in a conversation.',
    ],
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_isLast) {
      await _finish();
      return;
    }
    final target = _index + 1;
    if (MediaQuery.of(context).disableAnimations || !TickerMode.of(context)) {
      _controller.jumpToPage(target);
    } else {
      await _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() {
    // The router redirects to the welcome screen once this completes.
    return ref.read(onboardingCompleteProvider.notifier).complete();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Visibility(
                  visible: !_isLast,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                    onPressed: _finish,
                    child: const Text('Skip'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _PageContent(page: _pages[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Semantics(
                label: 'Page ${_index + 1} of ${_pages.length}',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 6,
                        width: i == _index ? 22 : 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color:
                              i == _index
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_isLast ? 'Get started' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageContent extends StatelessWidget {
  const _PageContent({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent =
        page.coralAccent
            ? (isDark ? Brand.coral : Brand.coralDeep)
            : (isDark ? Brand.teal : Brand.tealDeep);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(color: scheme.outline),
                    ),
                    child: Center(
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: 0.14),
                        ),
                        child: Icon(page.icon, size: 40, color: accent),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                Text(page.title, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 14),
                Text(
                  page.body,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (page.points.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  for (final point in page.points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Icon(
                              Icons.check_circle,
                              size: 18,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              point,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
