import 'package:flutter/material.dart';

import 'theme.dart';
import 'tokens.dart';

String formatCount(num n) {
  final s = n.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String formatDuration(int ms) {
  final total = ms ~/ 1000;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
  if (m > 0) return '${m}m ${s.toString().padLeft(2, '0')}s';
  return '${s}s';
}

String formatClock(int ms) {
  final total = ms ~/ 1000;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

String formatPercent(double v, {int decimals = 1}) =>
    '${(v * 100).toStringAsFixed(decimals)}%';

/// Surface with a 1px border and card radius. In dark mode the border carries
/// the hierarchy; light mode adds a barely-there shadow.
class KsCard extends StatelessWidget {
  const KsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KsSpace.cardPadding),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(KsRadius.card),
        border: Border.all(color: c.borderSubtle),
        boxShadow: c.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D101828),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
      ),
      child: child,
    );
  }
}

class KsSectionHeader extends StatelessWidget {
  const KsSectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: KsSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(title,
                style: KsType.section.copyWith(color: c.textPrimary)),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Headline metric tile. The `?` affordance carries the metric's written
/// definition — required by PRD principle P4, which says any number the UI
/// shows must be explainable in one sentence.
class KsStatTile extends StatelessWidget {
  const KsStatTile({
    super.key,
    required this.label,
    required this.value,
    this.definition,
    this.delta,
  });

  final String label;
  final String value;
  final String? definition;
  final String? delta;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return KsCard(
      // A minimum rather than a fixed height: tiles still align across a row at
      // the design's 112px, but a long delta string or a large text-scale
      // setting grows the tile instead of overflowing it.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 112 - KsSpace.cardPadding * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(label.toUpperCase(),
                      style: KsType.label.copyWith(color: c.textSecondary)),
                ),
                if (definition != null)
                  Tooltip(
                    message: definition!,
                    triggerMode: TooltipTriggerMode.tap,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.borderStrong),
                      ),
                      alignment: Alignment.center,
                      child: Text('?',
                          style: TextStyle(
                              fontSize: 10, color: c.textTertiary, height: 1)),
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value,
                      style: KsType.display.copyWith(color: c.textPrimary)),
                ),
                if (delta != null) ...[
                  const SizedBox(height: KsSpace.xs),
                  Text(delta!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KsType.caption.copyWith(color: c.textTertiary)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Segmented control used for range selection.
class KsSegmented<T> extends StatelessWidget {
  const KsSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
  });

  final List<T> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelOf;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(KsRadius.control),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in options)
            _Clickable(
              onTap: () => onChanged(o),
              child: AnimatedContainer(
                duration: KsMotion.fast,
                curve: KsMotion.curve,
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: o == selected ? c.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  labelOf(o),
                  style: KsType.small.copyWith(
                    fontWeight: FontWeight.w500,
                    color: o == selected ? c.onAccent : c.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A tappable region that keeps a visible focus ring — the focus indicator is
/// an accessibility requirement and is never removed.
class _Clickable extends StatelessWidget {
  const _Clickable({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KsRadius.control),
      focusColor: KsTheme.of(context).accent.withValues(alpha: 0.2),
      child: child,
    );
  }
}

class KsClickable extends StatelessWidget {
  const KsClickable({super.key, required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      _Clickable(onTap: onTap, child: child);
}

/// Horizontal bar used for "top keys" and application share.
class KsBar extends StatelessWidget {
  const KsBar({
    super.key,
    required this.fraction,
    this.height = 6,
    this.color,
  });

  final double fraction;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: c.inset,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(color: color ?? c.accent),
        ),
      ),
    );
  }
}

class KsEmptyState extends StatelessWidget {
  const KsEmptyState({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.inset,
                borderRadius: BorderRadius.circular(KsRadius.card),
                border: Border.all(color: c.borderStrong),
              ),
            ),
            const SizedBox(height: KsSpace.md),
            Text(message,
                textAlign: TextAlign.center,
                style: KsType.body.copyWith(color: c.textSecondary)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: KsSpace.lg),
              KsButton(label: actionLabel!, onTap: onAction!),
            ],
          ],
        ),
      ),
    );
  }
}

class KsButton extends StatelessWidget {
  const KsButton({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = true,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final bg = danger
        ? c.danger
        : primary
            ? c.accent
            : Colors.transparent;
    final fg = danger || primary ? c.onAccent : c.textSecondary;

    return _Clickable(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(KsRadius.control),
          border: primary || danger ? null : Border.all(color: c.borderStrong),
        ),
        child: Text(label,
            style: KsType.body.copyWith(
                color: fg,
                fontWeight: primary || danger ? FontWeight.w600 : null)),
      ),
    );
  }
}

/// Table header row.
class KsTableHeader extends StatelessWidget {
  const KsTableHeader({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: KsSpace.md),
      decoration: BoxDecoration(
        color: c.raised,
        borderRadius: BorderRadius.circular(KsRadius.control),
      ),
      child: Row(children: children),
    );
  }
}

class KsHeaderCell extends StatelessWidget {
  const KsHeaderCell(this.text,
      {super.key, this.flex = 1, this.width, this.align = TextAlign.left});

  final String text;
  final int flex;
  final double? width;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final c = KsTheme.of(context);
    final child = Text(text.toUpperCase(),
        textAlign: align, style: KsType.label.copyWith(color: c.textSecondary));
    return width != null
        ? SizedBox(width: width, child: child)
        : Expanded(flex: flex, child: child);
  }
}
