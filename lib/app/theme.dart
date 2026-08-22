import 'package:flutter/material.dart';

import 'tokens.dart';

/// Exposes the KeySense palette to the widget tree.
///
/// Widgets read `KsTheme.of(context)` rather than Material's ColorScheme, so
/// the palette stays exactly what the design specifies instead of being
/// reinterpreted through Material defaults.
class KsTheme extends InheritedWidget {
  const KsTheme({super.key, required this.colors, required super.child});

  final KsColors colors;

  static KsColors of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<KsTheme>();
    assert(t != null, 'KsTheme is missing from the widget tree');
    return t!.colors;
  }

  @override
  bool updateShouldNotify(KsTheme oldWidget) => colors != oldWidget.colors;
}

ThemeData buildMaterialTheme(KsColors c) {
  final base = c.isDark ? ThemeData.dark() : ThemeData.light();

  return base.copyWith(
    scaffoldBackgroundColor: c.canvas,
    canvasColor: c.canvas,
    colorScheme: base.colorScheme.copyWith(
      primary: c.accent,
      onPrimary: c.onAccent,
      surface: c.surface,
      onSurface: c.textPrimary,
      error: c.danger,
    ),
    textTheme: base.textTheme.apply(
      fontFamily: _fontFamily,
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
    ),
    dividerColor: c.borderSubtle,
    // Focus indication is a hard accessibility requirement and must never be
    // removed: 2px accent with a 2px offset.
    focusColor: c.accent,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.raised,
        border: Border.all(color: c.borderStrong),
        borderRadius: BorderRadius.circular(KsRadius.control),
      ),
      textStyle: KsType.body.copyWith(color: c.textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      waitDuration: const Duration(milliseconds: 400),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.borderStrong),
      thickness: const WidgetStatePropertyAll(8),
      radius: const Radius.circular(4),
    ),
  );
}

/// Inter is the specified face; Segoe UI Variable is the Windows fallback.
/// Both are resolved by the platform — no network fetch, which matters for a
/// product that must work with no network adapter present.
const String _fontFamily = 'Segoe UI Variable';

const List<String> kFontFallback = [
  'Segoe UI Variable',
  'Segoe UI',
  'Inter',
];
