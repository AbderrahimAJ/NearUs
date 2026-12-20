import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearus/app.dart';
import 'package:nearus/features/onboarding/onboarding_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();

  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
      child: TickerMode(enabled: false, child: const NearUsApp()),
    ),
  );
  await tester.pumpAndSettle();
  return sp;
}

void main() {
  testWidgets('first launch shows onboarding, not the welcome screen', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Closer, whatever the distance'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
  });

  testWidgets('walking through onboarding reaches welcome and persists', (
    tester,
  ) async {
    final prefs = await pumpApp(tester);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Private by design'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('A little closer, wherever you are.'), findsOneWidget);
    expect(
      find.text('No email. No password. Just a name to get started.'),
      findsOneWidget,
    );
    expect(prefs.getBool(OnboardingNotifier.storageKey), isTrue);
  });

  testWidgets('skip completes onboarding immediately', (tester) async {
    final prefs = await pumpApp(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    expect(prefs.getBool(OnboardingNotifier.storageKey), isTrue);
  });

  testWidgets('returning users go straight to welcome', (tester) async {
    await pumpApp(tester, prefs: {OnboardingNotifier.storageKey: true});

    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Closer, whatever the distance'), findsNothing);
  });

  testWidgets('get started opens honest anonymous profile setup', (
    tester,
  ) async {
    await pumpApp(tester, prefs: {OnboardingNotifier.storageKey: true});

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('What should we call you?'), findsOneWidget);
    expect(find.textContaining('No email address or password'), findsOneWidget);
    expect(find.textContaining('Backend not configured'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Create my account'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Create my account'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('privacy sheet opens from the welcome screen', (tester) async {
    await pumpApp(tester, prefs: {OnboardingNotifier.storageKey: true});

    await tester.tap(find.text('How NearUs protects your privacy'));
    await tester.pumpAndSettle();

    expect(find.text('Your location, your rules'), findsOneWidget);
    expect(find.text('No location history'), findsOneWidget);

    final sheetScrollable =
        find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .last;
    await tester.scrollUntilVisible(
      find.text('Got it'),
      300,
      scrollable: sheetScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Your location, your rules'), findsNothing);
  });
}
