import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keysense/app/theme.dart';
import 'package:keysense/app/tokens.dart';
import 'package:keysense/app/widgets.dart';
import 'package:keysense/features/onboarding/onboarding_screen.dart';

/// Layout regression tests.
///
/// A RenderFlex overflow is invisible in release builds but clips content, so
/// it has to be caught mechanically rather than by looking at the window. This
/// suite walks every onboarding step at several window sizes and fails on any
/// overflow — the exact failure mode that shipped in the stat tiles.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(1280, 800),
  KsColors colors = KsColors.dark,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: buildMaterialTheme(colors),
        home: KsTheme(colors: colors, child: child),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _expectNoOverflow(WidgetTester tester, String context) async {
  final error = tester.takeException();
  expect(error, isNull, reason: 'layout overflow in $context: $error');
}

void main() {
  group('onboarding renders every step without overflow', () {
    // 1280x800 is the stated minimum window; the smaller sizes stand in for a
    // user who has resized down or is running display scaling.
    const sizes = [
      Size(1280, 800),
      Size(1100, 720),
      Size(1024, 680),
    ];

    for (final size in sizes) {
      for (final theme in [KsColors.dark, KsColors.light]) {
        final label =
            '${size.width.toInt()}x${size.height.toInt()} '
            '${theme.isDark ? 'dark' : 'light'}';

        testWidgets('all five steps at $label', (tester) async {
          await _pump(tester, const OnboardingScreen(),
              size: size, colors: theme);
          await _expectNoOverflow(tester, 'onboarding step 1 at $label');

          // Walk forward through every step via the Continue button.
          for (var step = 2; step <= 5; step++) {
            final next = find.text('Continue');
            expect(next, findsOneWidget,
                reason: 'no Continue button on step ${step - 1}');
            await tester.tap(next);
            await tester.pumpAndSettle();
            await _expectNoOverflow(tester, 'onboarding step $step at $label');
          }

          // The final step must offer an explicit opt-in and an opt-out.
          expect(find.text('Enable tracking'), findsWidgets);
          expect(find.text('Not now'), findsOneWidget);
        });
      }
    }
  });

  group('onboarding content invariants', () {
    testWidgets('the privacy step names what KeySense cannot do',
        (tester) async {
      await _pump(tester, const OnboardingScreen());
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }

      // Stating the limits is what makes the promises credible to this
      // audience; a refactor must not quietly drop them.
      expect(find.textContaining('administrator'), findsOneWidget);
      expect(find.textContaining('not complete protection'), findsOneWidget);
      expect(find.text('Never stored'.toUpperCase()), findsOneWidget);
    });

    testWidgets('startup toggle defaults to off', (tester) async {
      await _pump(tester, const OnboardingScreen());
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }

      final toggle = tester.widget<Switch>(find.byType(Switch));
      expect(toggle.value, isFalse,
          reason: 'nothing on the startup step may be pre-selected');
    });
  });

  group('stat tile', () {
    testWidgets('does not overflow with a long delta at minimum width',
        (tester) async {
      // The shipped regression: a wrapping delta string pushed a fixed-height
      // column 16px over.
      await _pump(
        tester,
        const Center(
          child: SizedBox(
            width: 150,
            child: KsStatTile(
              label: 'Correction ratio',
              value: '12,345,678',
              definition: 'A definition long enough to wrap several times.',
              delta: '+128% vs previous',
            ),
          ),
        ),
      );
      await _expectNoOverflow(tester, 'stat tile at 150px');
    });

    testWidgets('grows rather than clipping at large text scale',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildMaterialTheme(KsColors.dark),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: KsTheme(
                colors: KsColors.dark,
                child: const Center(
                  child: SizedBox(
                    width: 150,
                    child: KsStatTile(
                      label: 'Active typing',
                      value: '2h 14m',
                      delta: '+12% vs previous',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await _expectNoOverflow(tester, 'stat tile at 1.5x text scale');
    });
  });
}
