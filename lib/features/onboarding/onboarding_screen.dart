import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../core/app_log.dart';
import '../../domain/tracking.dart';

final _stepProvider = StateProvider<int>((_) => 0);
final _autostartChoiceProvider = StateProvider<bool>((_) => false);

/// First-run experience.
///
/// Nothing is collected until the final step, and the copy says so at every
/// stage. Step three states the product's limits as plainly as its promises —
/// with this audience, naming what KeySense cannot protect is what makes the
/// rest credible.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const _steps = [
    'Welcome',
    'What it measures',
    'Privacy',
    'Startup',
    'Enable',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final step = ref.watch(_stepProvider);

    return Scaffold(
      backgroundColor: c.canvas,
      body: Column(
        children: [
          _TopBar(),
          // Only the step content scrolls. Navigation stays pinned to the
          // bottom of the window: at 1280x800 — the stated minimum size — a
          // scrolling Continue button sat below the fold, so a first-run user
          // would have had to scroll to find the way forward.
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: KsSpace.xl, vertical: KsSpace.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _progress(c, step),
                      const SizedBox(height: KsSpace.xl),
                      switch (step) {
                        0 => _welcome(c),
                        1 => _measures(c),
                        2 => _privacy(c),
                        3 => _startup(c, ref),
                        _ => _enable(c, ref),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.borderSubtle)),
            ),
            padding: const EdgeInsets.symmetric(
                horizontal: KsSpace.xl, vertical: KsSpace.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: _nav(c, ref, step),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progress(KsColors c, int step) => Row(
        children: [
          for (var i = 0; i < _steps.length; i++) ...[
            if (i > 0) const SizedBox(width: KsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: i <= step ? c.accent : c.borderSubtle,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: KsSpace.sm),
                  Text(_steps[i].toUpperCase(),
                      style: KsType.label.copyWith(
                          color: i <= step ? c.textSecondary : c.textTertiary)),
                ],
              ),
            ),
          ],
        ],
      );

  Widget _welcome(KsColors c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: KsSpace.lg),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.raised,
                  borderRadius: BorderRadius.circular(KsRadius.card),
                  border: Border.all(color: c.borderStrong),
                ),
                alignment: Alignment.center,
                child: Text('K',
                    style: KsType.section.copyWith(color: c.accent)),
              ),
              const SizedBox(width: KsSpace.md),
              Text('KeySense',
                  style: KsType.display.copyWith(color: c.textPrimary)),
            ],
          ),
          const SizedBox(height: KsSpace.xl),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              'KeySense measures how you type — never what you type.',
              style: KsType.title.copyWith(color: c.textPrimary, height: 1.35),
            ),
          ),
          const SizedBox(height: KsSpace.lg),
          Text(
            'Five short steps. Nothing is collected until you turn tracking on '
            'at the end.',
            style: KsType.body.copyWith(color: c.textSecondary),
          ),
        ],
      );

  Widget _measures(KsColors c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What it measures',
              style: KsType.title.copyWith(color: c.textPrimary)),
          const SizedBox(height: KsSpace.xl),
          LayoutBuilder(builder: (context, box) {
            final w = (box.maxWidth - KsSpace.gutter) / 2;
            const items = [
              ('Counts', 'Keys pressed',
                  'Every key, counted by position on the keyboard. Holding a '
                      'key counts once, not once per repeat.'),
              ('Time', 'Typing sessions',
                  'A session starts when you begin typing and ends after two '
                      'minutes of quiet, or when your PC locks or sleeps.'),
              ('Context', 'Which application',
                  'The name of the program you were typing into — Word, Chrome, '
                      'your editor. Not the document, not the tab.'),
              ('Shape', 'A keyboard heatmap',
                  'Your whole keyboard, coloured by how hard each key works.'),
            ];
            return Wrap(
              spacing: KsSpace.gutter,
              runSpacing: KsSpace.gutter,
              children: [
                for (final i in items)
                  SizedBox(
                    width: w.clamp(280.0, double.infinity),
                    child: KsCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(i.$1.toUpperCase(),
                              style: KsType.label
                                  .copyWith(color: c.textSecondary)),
                          const SizedBox(height: KsSpace.sm),
                          Text(i.$2,
                              style: KsType.section
                                  .copyWith(color: c.textPrimary)),
                          const SizedBox(height: KsSpace.sm),
                          Text(i.$3,
                              style: KsType.body.copyWith(
                                  color: c.textSecondary, height: 1.5)),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      );

  Widget _privacy(KsColors c) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Privacy', style: KsType.title.copyWith(color: c.textPrimary)),
          const SizedBox(height: KsSpace.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              'KeySense stores counters. It has no code that captures text, '
              'and no code that sends anything to a network.',
              style: KsType.body.copyWith(color: c.textSecondary, height: 1.5),
            ),
          ),
          const SizedBox(height: KsSpace.xl),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _column(c, 'Stored', true, const [
                    'How many times each key was pressed',
                    'Shortcut counts, such as Ctrl+C',
                    'When sessions started and how long you typed',
                    'Which application was in front',
                  ]),
                ),
                const SizedBox(width: KsSpace.gutter),
                Expanded(
                  child: _column(c, 'Never stored', false, const [
                    'Anything you typed',
                    'The order your keys were pressed in',
                    'Window titles and document names',
                    'Clipboard contents',
                    'Screenshots',
                  ]),
                ),
              ],
            ),
          ),
          const SizedBox(height: KsSpace.gutter),
          Container(
            padding: const EdgeInsets.all(KsSpace.lg),
            decoration: BoxDecoration(
              color: c.inset,
              borderRadius: BorderRadius.circular(KsRadius.card),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('What KeySense cannot do'.toUpperCase(),
                    style: KsType.label.copyWith(color: c.textSecondary)),
                const SizedBox(height: KsSpace.md),
                Text(
                  'It cannot see input to apps running as administrator, or to '
                  'Windows sign-in and UAC prompts — those keystrokes are '
                  'missing from your statistics entirely. Excluding an app '
                  'reduces exposure but is not complete protection.',
                  style: KsType.body
                      .copyWith(color: c.textSecondary, height: 1.55),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _column(KsColors c, String title, bool stored, List<String> rows) =>
      KsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: stored ? c.accent : null,
                    border: stored ? null : Border.all(color: c.textTertiary),
                  ),
                ),
                const SizedBox(width: KsSpace.sm),
                Text(title.toUpperCase(),
                    style: KsType.label.copyWith(color: c.textSecondary)),
              ],
            ),
            const SizedBox(height: KsSpace.lg),
            for (final r in rows)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: KsSpace.md),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.borderSubtle)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!stored) ...[
                      Container(
                        width: 10,
                        height: 1,
                        margin: const EdgeInsets.only(top: 10),
                        color: c.textTertiary,
                      ),
                      const SizedBox(width: KsSpace.md),
                    ],
                    Expanded(
                      child: Text(r,
                          style: KsType.body.copyWith(
                              color:
                                  stored ? c.textPrimary : c.textSecondary)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _startup(KsColors c, WidgetRef ref) {
    final enabled = ref.watch(_autostartChoiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Start with Windows',
            style: KsType.title.copyWith(color: c.textPrimary)),
        const SizedBox(height: KsSpace.xl),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: KsCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Launch KeySense when I sign in',
                          style: KsType.body.copyWith(color: c.textPrimary)),
                      const SizedBox(height: 4),
                      Text(
                        enabled
                            ? 'On. You can change this later in Settings.'
                            : 'Off. You can change this later in Settings.',
                        style:
                            KsType.caption.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: enabled,
                  activeThumbColor: c.onAccent,
                  activeTrackColor: c.accent,
                  onChanged: (v) =>
                      ref.read(_autostartChoiceProvider.notifier).state = v,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KsSpace.md),
        Text('Nothing on this screen is pre-selected.',
            style: KsType.caption.copyWith(color: c.textTertiary)),
      ],
    );
  }

  Widget _enable(KsColors c, WidgetRef ref) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enable tracking',
              style: KsType.title.copyWith(color: c.textPrimary)),
          const SizedBox(height: KsSpace.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              'Nothing has been collected so far. Collection begins when you '
              'press the button below, and stops whenever you pause it — from '
              'the title bar, the system tray, or Settings.',
              style: KsType.body.copyWith(color: c.textSecondary, height: 1.55),
            ),
          ),
          const SizedBox(height: KsSpace.xl),
          Row(
            children: [
              KsButton(
                label: 'Enable tracking',
                onTap: () => _finish(ref, enableTracking: true),
              ),
              const SizedBox(width: KsSpace.md),
              KsButton(
                label: 'Not now',
                primary: false,
                onTap: () => _finish(ref, enableTracking: false),
              ),
            ],
          ),
          const SizedBox(height: KsSpace.md),
          Text(
            '"Not now" opens KeySense with tracking paused.',
            style: KsType.caption.copyWith(color: c.textTertiary),
          ),
        ],
      );

  Future<void> _finish(WidgetRef ref, {required bool enableTracking}) async {
    AppLog.write('onboarding: finish (enable=$enableTracking)');
    final settings = ref.read(settingsProvider);
    final autostart = ref.read(_autostartChoiceProvider);

    // Each step is guarded individually. Writing the autostart entry or
    // installing the hook can fail on a given machine, and neither is a reason
    // to leave the user stranded on the last onboarding screen.
    await AppLog.guard('onboarding.setAutostart',
        () => ref.read(startupServiceProvider).setEnabled(autostart));
    await AppLog.guard('onboarding.saveSettings', () async {
      await settings.setAutostart(autostart);
      await settings.setTrackingMode(
          enableTracking ? TrackingMode.standard : TrackingMode.paused);
      await settings.setOnboardingComplete(true);
    });

    if (enableTracking) {
      await AppLog.guard(
          'onboarding.startTracking', () => ref.read(collectorProvider).start());
    }

    ref.read(onboardingCompleteProvider.notifier).state = true;
    AppLog.write('onboarding: complete');
  }

  Widget _nav(KsColors c, WidgetRef ref, int step) => Row(
        children: [
          if (step > 0)
            KsButton(
              label: 'Back',
              primary: false,
              onTap: () => ref.read(_stepProvider.notifier).state = step - 1,
            ),
          const Spacer(),
          Text('${step + 1} of ${_steps.length}',
              style: KsType.caption.copyWith(color: c.textTertiary)),
          if (step < _steps.length - 1) ...[
            const SizedBox(width: KsSpace.md),
            KsButton(
              label: 'Continue',
              onTap: () => ref.read(_stepProvider.notifier).state = step + 1,
            ),
          ],
        ],
      );
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: c.raised,
              borderRadius: BorderRadius.circular(KsRadius.control),
              border: Border.all(color: c.borderStrong),
            ),
            alignment: Alignment.center,
            child: Text('K',
                style: KsType.caption
                    .copyWith(color: c.accent, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: KsSpace.sm),
          Text('KeySense',
              style: KsType.bodyStrong.copyWith(color: c.textPrimary)),
          const Spacer(),
          Container(
            height: 26,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KsRadius.control),
              border: Border.all(
                  color: c.borderStrong, style: BorderStyle.solid),
            ),
            alignment: Alignment.center,
            child: Text('◌  Not tracking yet',
                style: KsType.small.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}
