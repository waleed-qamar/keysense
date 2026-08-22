import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../app/tokens.dart';
import '../../app/widgets.dart';
import '../../data/statistics_reader.dart';
import '../../domain/keyboard_layout.dart';
import 'heatmap.dart';

final _tableViewProvider = StateProvider<bool>((_) => false);

class KeyboardScreen extends ConsumerWidget {
  const KeyboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = KsTheme.of(context);
    final range = ref.watch(rangeProvider);
    final showTable = ref.watch(_tableViewProvider);
    final keys = ref.watch(keyCountsProvider).valueOrNull ?? const <KeyCount>[];
    final counts = {for (final k in keys) k.keyId: k.count};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Keyboard',
                      style: KsType.title.copyWith(color: c.textPrimary)),
                  const SizedBox(height: KsSpace.xs),
                  Text('ANSI 104 · all applications · ${range.label}',
                      style: KsType.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
            KsSegmented<StatsRange>(
              options: StatsRange.values,
              selected: range,
              labelOf: (r) => r.label,
              onChanged: (r) => ref.read(rangeProvider.notifier).state = r,
            ),
            const SizedBox(width: KsSpace.md),
            KsSegmented<bool>(
              options: const [false, true],
              selected: showTable,
              labelOf: (v) => v ? 'Table' : 'Heatmap',
              onChanged: (v) => ref.read(_tableViewProvider.notifier).state = v,
            ),
          ],
        ),
        const SizedBox(height: KsSpace.xl),
        _summary(context, keys),
        const SizedBox(height: KsSpace.xl),
        if (showTable) _table(context, keys) else _heatmap(context, counts),
      ],
    );
  }

  Widget _summary(BuildContext context, List<KeyCount> keys) {
    final total = keys.fold<int>(0, (a, b) => a + b.count);
    final top = keys.isEmpty ? null : keys.first;

    // Hand balance is computed from physical key position, which is exactly
    // what the layout data encodes.
    var left = 0, right = 0;
    for (final k in keys) {
      final side = _handOf(k.keyId);
      if (side == _Hand.left) left += k.count;
      if (side == _Hand.right) right += k.count;
    }
    final handTotal = left + right;

    final tiles = [
      ('Total presses', formatCount(total)),
      ('Most pressed', top == null ? '—' : keyDisplayName(top.keyId)),
      ('Keys used', '${keys.where((k) => k.count > 0).length}'),
      (
        'Left / right hand',
        handTotal == 0
            ? '—'
            : '${((left / handTotal) * 100).round()}% / '
                '${((right / handTotal) * 100).round()}%'
      ),
    ];

    return LayoutBuilder(builder: (context, box) {
      final w = (box.maxWidth - KsSpace.gutter * 3) / 4;
      return Wrap(
        spacing: KsSpace.gutter,
        runSpacing: KsSpace.gutter,
        children: [
          for (final t in tiles)
            SizedBox(
              width: w.clamp(160.0, double.infinity),
              child: KsCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: KsSpace.cardPadding, vertical: KsSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.$1.toUpperCase(),
                        style: KsType.label
                            .copyWith(color: KsTheme.of(context).textSecondary)),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(t.$2,
                          style: KsType.title
                              .copyWith(color: KsTheme.of(context).textPrimary)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _heatmap(BuildContext context, Map<String, int> counts) {
    final c = KsTheme.of(context);
    return KsCard(
      padding: const EdgeInsets.all(KsSpace.xl),
      child: _HoverAwareHeatmap(counts: counts, colors: c),
    );
  }

  Widget _table(BuildContext context, List<KeyCount> keys) {
    final c = KsTheme.of(context);
    final total = keys.fold<int>(0, (a, b) => a + b.count);
    final max = keys.isEmpty ? 1 : keys.first.count;

    return KsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KsSectionHeader(
            'Presses per key',
            trailing: Text('Same data, no colour encoding',
                style: KsType.caption.copyWith(color: c.textTertiary)),
          ),
          const KsTableHeader(children: [
            KsHeaderCell('#', width: 40),
            KsHeaderCell('Key'),
            KsHeaderCell('Presses', width: 120, align: TextAlign.right),
            KsHeaderCell('Share', width: 100, align: TextAlign.right),
            KsHeaderCell('', width: 200),
          ]),
          if (keys.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: KsSpace.xl),
              child: Center(
                child: Text('No keys recorded in this range.',
                    style: KsType.body.copyWith(color: c.textSecondary)),
              ),
            )
          else
            for (var i = 0; i < keys.length; i++)
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: KsSpace.md),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.borderSubtle)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      child: Text('${i + 1}',
                          style:
                              KsType.small.copyWith(color: c.textTertiary)),
                    ),
                    Expanded(
                      child: Text(keyDisplayName(keys[i].keyId),
                          style: KsType.small.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w500)),
                    ),
                    SizedBox(
                      width: 120,
                      child: Text(formatCount(keys[i].count),
                          textAlign: TextAlign.right,
                          style: KsType.small.copyWith(color: c.textPrimary)),
                    ),
                    SizedBox(
                      width: 100,
                      child: Text(
                        total == 0
                            ? '—'
                            : '${((keys[i].count / total) * 100).toStringAsFixed(2)}%',
                        textAlign: TextAlign.right,
                        style: KsType.small.copyWith(color: c.textSecondary),
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: Padding(
                        padding: const EdgeInsets.only(left: KsSpace.xl),
                        child: KsBar(
                          fraction: keys[i].count / max,
                          height: 4,
                          color: c.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _HoverAwareHeatmap extends StatefulWidget {
  const _HoverAwareHeatmap({required this.counts, required this.colors});
  final Map<String, int> counts;
  final KsColors colors;

  @override
  State<_HoverAwareHeatmap> createState() => _HoverAwareHeatmapState();
}

class _HoverAwareHeatmapState extends State<_HoverAwareHeatmap> {
  ({String keyId, int count})? _hover;

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Presses per key',
                  style: KsType.section.copyWith(color: c.textPrimary)),
            ),
            Text(
              _hover == null
                  ? 'Hover a key for its count'
                  : '${keyDisplayName(_hover!.keyId)} · '
                      '${formatCount(_hover!.count)}',
              style: KsType.small.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: KsSpace.xl),
        Container(
          padding: const EdgeInsets.all(KsSpace.xl),
          decoration: BoxDecoration(
            color: c.inset,
            borderRadius: BorderRadius.circular(KsRadius.control),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: KeyboardHeatmap(
              counts: widget.counts,
              onHoverChanged: (h) => setState(() => _hover = h),
            ),
          ),
        ),
        const SizedBox(height: KsSpace.xl),
        const HeatmapLegend(compact: true),
      ],
    );
  }
}

enum _Hand { left, right, none }

_Hand _handOf(String keyId) {
  const left = {
    'KeyQ', 'KeyW', 'KeyE', 'KeyR', 'KeyT', 'KeyA', 'KeyS', 'KeyD', 'KeyF',
    'KeyG', 'KeyZ', 'KeyX', 'KeyC', 'KeyV', 'KeyB',
    'Digit1', 'Digit2', 'Digit3', 'Digit4', 'Digit5',
    'Backquote', 'Tab', 'CapsLock', 'ShiftLeft', 'ControlLeft', 'AltLeft',
    'MetaLeft', 'Escape',
  };
  const right = {
    'KeyY', 'KeyU', 'KeyI', 'KeyO', 'KeyP', 'KeyH', 'KeyJ', 'KeyK', 'KeyL',
    'KeyN', 'KeyM',
    'Digit6', 'Digit7', 'Digit8', 'Digit9', 'Digit0',
    'Minus', 'Equal', 'BracketLeft', 'BracketRight', 'Backslash',
    'Semicolon', 'Quote', 'Enter', 'Comma', 'Period', 'Slash',
    'ShiftRight', 'ControlRight', 'AltRight', 'MetaRight', 'Backspace',
    'ContextMenu',
  };
  if (left.contains(keyId)) return _Hand.left;
  if (right.contains(keyId)) return _Hand.right;
  return _Hand.none; // Space, numpad, navigation: not attributable
}
