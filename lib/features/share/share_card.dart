import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../data/statistics_reader.dart';
import '../keyboard/heatmap.dart';

/// A composed image for sharing, not a screenshot.
///
/// The MVP is being published to see whether anyone cares, and that depends on
/// people showing it to other people. A cropped dashboard is a worse artifact
/// than something laid out for a feed, so this is deliberately its own render.
///
/// It is generated only on explicit request and written to a file the user
/// chooses. There is no upload path anywhere in the codebase.
class ShareCard extends ConsumerStatefulWidget {
  const ShareCard({super.key});

  static const double width = 1200;
  static const double height = 675;

  @override
  ConsumerState<ShareCard> createState() => ShareCardState();
}

class ShareCardState extends ConsumerState<ShareCard> {
  final GlobalKey _boundary = GlobalKey();

  /// Renders the card at 2x and writes a PNG. Returns the file.
  Future<File> capture(String directory) async {
    final object = _boundary.currentContext!.findRenderObject()!;
    final boundary = object as RenderRepaintBoundary;

    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final file = File(p.join(directory, 'keysense-$stamp.png'));
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final range = ref.watch(rangeProvider);
    final summary =
        ref.watch(dashboardSummaryProvider).valueOrNull ?? DashboardSummary.empty;
    final keys = ref.watch(keyCountsProvider).valueOrNull ?? const <KeyCount>[];
    final counts = {for (final k in keys) k.keyId: k.count};
    final wpm = summary.estimatedWpm;

    return RepaintBoundary(
      key: _boundary,
      child: Container(
        width: ShareCard.width,
        height: ShareCard.height,
        padding: const EdgeInsets.all(56),
        color: c.canvas,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text('K',
                      style: KsType.bodyStrong.copyWith(color: c.onAccent)),
                ),
                const SizedBox(width: KsSpace.md),
                Text('KeySense',
                    style: KsType.section.copyWith(
                        color: c.textPrimary, fontSize: 20)),
                const Spacer(),
                Text(range.label.toUpperCase(),
                    style: KsType.label.copyWith(
                        color: c.textSecondary, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 40),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _figure(c, formatCount(summary.totalPresses), 'keys'),
                const SizedBox(width: 56),
                _figure(c, formatCount(summary.estimatedWords), 'est. words'),
                const SizedBox(width: 56),
                _figure(c, formatDuration(summary.activeTypingMs),
                    'active typing'),
                if (wpm != null) ...[
                  const SizedBox(width: 56),
                  _figure(c, wpm.round().toString(), 'est. WPM'),
                ],
              ],
            ),
            const SizedBox(height: 44),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: KeyboardHeatmap(
                    counts: counts,
                    unit: 40,
                    interactive: false,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const HeatmapLegend(compact: true),
                const Spacer(),
                Text('Measures how you type, never what you type',
                    style: KsType.caption.copyWith(
                        color: c.textTertiary, fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _figure(KsColors c, String value, String label) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: KsType.display.copyWith(
                  color: c.textPrimary, fontSize: 52, height: 1.1)),
          const SizedBox(height: 6),
          Text(label.toUpperCase(),
              style: KsType.label.copyWith(color: c.textSecondary, fontSize: 13)),
        ],
      );
}

/// Opens a preview of the share card with a save action.
Future<void> showShareCardDialog(BuildContext context, WidgetRef ref) async {
  final c = KsTheme.of(context);
  final cardKey = GlobalKey<ShareCardState>();
  String? saved;

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => Dialog(
        backgroundColor: c.surface,
        insetPadding: const EdgeInsets.all(KsSpace.xxl),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KsRadius.modal),
          side: BorderSide(color: c.borderStrong),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(KsSpace.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Share card',
                    style: KsType.section.copyWith(color: c.textPrimary)),
                const SizedBox(height: KsSpace.xs),
                Text(
                  'A 1200x675 image of your statistics. Nothing is uploaded — '
                  'the file is written to your KeySense data folder.',
                  style: KsType.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: KsSpace.xl),
                // Rendered at half scale for preview; captured at full size.
                ClipRRect(
                  borderRadius: BorderRadius.circular(KsRadius.card),
                  child: SizedBox(
                    width: ShareCard.width / 2,
                    height: ShareCard.height / 2,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: KsTheme(
                        colors: c,
                        child: ShareCard(key: cardKey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: KsSpace.xl),
                Row(
                  children: [
                    if (saved != null)
                      Expanded(
                        child: Text('Saved to $saved',
                            style: KsType.small
                                .copyWith(color: c.textSecondary)),
                      )
                    else
                      const Spacer(),
                    KsButton(
                      label: 'Close',
                      primary: false,
                      onTap: () => Navigator.of(ctx).pop(),
                    ),
                    const SizedBox(width: KsSpace.md),
                    KsButton(
                      label: 'Save PNG',
                      onTap: () async {
                        final dir = ref.read(appPathsProvider).dataDir;
                        final file =
                            await cardKey.currentState!.capture(dir.path);
                        setState(() => saved = file.path);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
