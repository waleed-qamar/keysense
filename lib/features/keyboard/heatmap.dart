import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../domain/keyboard_layout.dart';

/// The keyboard heatmap — the product's signature view.
///
/// Colour is never the only encoding: every key reports its count on hover, and
/// the Keyboard screen carries an equivalent table view rendered from this same
/// layout data (PRD §16).
class KeyboardHeatmap extends StatefulWidget {
  const KeyboardHeatmap({
    super.key,
    required this.counts,
    this.layout = KeyboardLayout.ansi104,
    this.unit = 40,
    this.gap = 6,
    this.interactive = true,
    this.onHoverChanged,
  });

  final Map<String, int> counts;
  final KeyboardLayout layout;
  final double unit;
  final double gap;
  final bool interactive;
  final ValueChanged<({String keyId, int count})?>? onHoverChanged;

  @override
  State<KeyboardHeatmap> createState() => _KeyboardHeatmapState();
}

class _KeyboardHeatmapState extends State<KeyboardHeatmap> {
  String? _hovered;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _block(c, widget.layout.main),
        SizedBox(width: widget.unit * 0.6),
        _block(c, widget.layout.navigation),
        SizedBox(width: widget.unit * 0.6),
        _block(c, widget.layout.numpad),
      ],
    );
  }

  Widget _block(KsColors c, KeyBlock block) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < block.rows.length; i++) ...[
            if (i > 0) SizedBox(height: widget.gap),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var j = 0; j < block.rows[i].keys.length; j++) ...[
                  if (j > 0) SizedBox(width: widget.gap),
                  _cap(c, block.rows[i].keys[j]),
                ],
              ],
            ),
          ],
        ],
      );

  Widget _cap(KsColors c, KeyCap cap) {
    final width = widget.unit * cap.units + widget.gap * (cap.units - 1);

    if (cap.isSpacer) {
      return SizedBox(width: width, height: widget.unit);
    }

    final count = widget.counts[cap.keyId] ?? 0;
    final bucket = heatBucket(count);
    final isHovered = _hovered == cap.keyId;

    final cell = Container(
      width: width,
      height: widget.unit,
      decoration: BoxDecoration(
        color: c.heatRamp[bucket],
        borderRadius: BorderRadius.circular(KsRadius.keyCap),
        border: Border.all(
          color: isHovered ? c.accent : c.borderSubtle,
          width: isHovered ? 1.5 : 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        cap.label,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: KsType.mono.copyWith(color: c.heatForeground(bucket)),
      ),
    );

    if (!widget.interactive) return cell;

    return MouseRegion(
      onEnter: (_) => _setHover(cap.keyId!, count),
      onExit: (_) => _setHover(null, 0),
      child: Semantics(
        label: '${keyDisplayName(cap.keyId!)}: $count presses',
        child: Tooltip(
          message: '${keyDisplayName(cap.keyId!)} · ${_formatted(count)}',
          child: cell,
        ),
      ),
    );
  }

  void _setHover(String? keyId, int count) {
    if (_hovered == keyId) return;
    setState(() => _hovered = keyId);
    widget.onHoverChanged
        ?.call(keyId == null ? null : (keyId: keyId, count: count));
  }

  static String _formatted(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}

/// Discrete, labelled legend. Required by the design — a bare gradient bar
/// does not tell the reader what a colour means.
class HeatmapLegend extends StatelessWidget {
  const HeatmapLegend({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final children = [
      for (var i = 0; i < c.heatRamp.length; i++)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 16 : 20,
              height: compact ? 16 : 20,
              decoration: BoxDecoration(
                color: c.heatRamp[i],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: c.borderSubtle),
              ),
            ),
            const SizedBox(width: KsSpace.sm),
            Text(heatLegendLabels[i],
                style: KsType.caption.copyWith(color: c.textSecondary)),
          ],
        ),
    ];

    if (compact) {
      return Wrap(spacing: KsSpace.lg, runSpacing: KsSpace.sm, children: children);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final child in children) ...[
          child,
          const SizedBox(height: KsSpace.sm),
        ],
      ],
    );
  }
}
