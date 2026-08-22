import 'package:flutter/widgets.dart';

/// Design tokens, transcribed from `docs/KeySense.dc.html`.
///
/// These are the single source of colour and spacing truth. Widgets read from
/// [KsTheme] rather than hard-coding values, so the light and dark palettes
/// cannot drift apart.
@immutable
class KsColors {
  const KsColors({
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.inset,
    required this.borderSubtle,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.accentMuted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onAccent,
    required this.heatRamp,
    required this.isDark,
  });

  final Color canvas;
  final Color surface;
  final Color raised;
  final Color inset;
  final Color borderSubtle;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color accent;
  final Color accentMuted;
  final Color success;
  final Color warning;
  final Color danger;

  /// Foreground for text placed on an accent-filled surface.
  final Color onAccent;

  /// Seven stops, monotonically increasing in lightness so the ramp survives
  /// greyscale and colour-blind viewing.
  final List<Color> heatRamp;

  final bool isDark;

  static const dark = KsColors(
    canvas: Color(0xFF0F1115),
    surface: Color(0xFF171A21),
    raised: Color(0xFF1E222B),
    inset: Color(0xFF0B0D11),
    borderSubtle: Color(0xFF232833),
    borderStrong: Color(0xFF323947),
    textPrimary: Color(0xFFE6E9EF),
    textSecondary: Color(0xFF9AA3B2),
    textTertiary: Color(0xFF68717F),
    accent: Color(0xFF7C8CF8),
    accentMuted: Color(0xFF2A3054),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    onAccent: Color(0xFF0F1115),
    heatRamp: [
      Color(0xFF181B22),
      Color(0xFF23294A),
      Color(0xFF2E4180),
      Color(0xFF3F5CBE),
      Color(0xFF6C7FF0),
      Color(0xFFA78BFA),
      Color(0xFFF2A65A),
    ],
    isDark: true,
  );

  static const light = KsColors(
    canvas: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF1F3F6),
    inset: Color(0xFFFAFBFC),
    borderSubtle: Color(0xFFE4E7EC),
    borderStrong: Color(0xFFCBD1DA),
    textPrimary: Color(0xFF12151B),
    textSecondary: Color(0xFF5A6373),
    textTertiary: Color(0xFF8A93A3),
    accent: Color(0xFF4F5FD6),
    accentMuted: Color(0xFFDFE3FA),
    success: Color(0xFF15A05A),
    warning: Color(0xFFB45309),
    danger: Color(0xFFDC2626),
    onAccent: Color(0xFFFFFFFF),
    heatRamp: [
      Color(0xFFEDEFF3),
      Color(0xFFD6DCF5),
      Color(0xFFB0BDF0),
      Color(0xFF8496E8),
      Color(0xFF6C7FF0),
      Color(0xFF9B78F0),
      Color(0xFFE08A32),
    ],
    isDark: false,
  );

  /// Text colour that stays legible against a given heat bucket.
  Color heatForeground(int bucket) {
    if (isDark) {
      if (bucket <= 1) return textSecondary;
      if (bucket <= 3) return textPrimary;
      return const Color(0xFF0F1115);
    }
    return bucket <= 3 ? const Color(0xFF12151B) : const Color(0xFFFFFFFF);
  }
}

/// Bucket thresholds from the design spec. Deliberately fixed rather than
/// relative to the maximum, so a key's colour means the same thing across
/// screens and ranges.
int heatBucket(int count) {
  if (count <= 0) return 0;
  if (count < 8000) return 1;
  if (count < 30000) return 2;
  if (count < 90000) return 3;
  if (count < 160000) return 4;
  if (count < 300000) return 5;
  return 6;
}

const List<String> heatLegendLabels = [
  'None',
  '1 – 7,999',
  '8,000 – 29,999',
  '30,000 – 89,999',
  '90,000 – 159,999',
  '160,000 – 299,999',
  '300,000+',
];

/// 4px base; the spec uses 4/8/12/16/24/32/48.
class KsSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  static const double cardPadding = 20;
  static const double gutter = 16;

  const KsSpace._();
}

class KsRadius {
  static const double control = 6;
  static const double card = 10;
  static const double modal = 14;
  static const double keyCap = 6;

  const KsRadius._();
}

/// Type scale. All numeric values use tabular figures so counters do not
/// jitter as digits change.
class KsType {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
      fontSize: 34, height: 40 / 34, fontWeight: FontWeight.w600,
      letterSpacing: -0.68, fontFeatures: tabular);
  static const title = TextStyle(
      fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w600,
      letterSpacing: -0.22);
  static const section = TextStyle(
      fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 14, height: 20 / 14);
  static const bodyStrong = TextStyle(
      fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  static const small = TextStyle(fontSize: 13, height: 18 / 13,
      fontFeatures: tabular);
  static const label = TextStyle(
      fontSize: 11, height: 14 / 11, fontWeight: FontWeight.w500,
      letterSpacing: 0.44);
  static const caption = TextStyle(fontSize: 11, height: 14 / 11);
  static const mono = TextStyle(fontSize: 12, height: 1,
      fontWeight: FontWeight.w500, fontFeatures: tabular);

  const KsType._();
}

/// Motion: 120ms for hover/press, 180ms for panels. Charts animate once on
/// load, never on refresh; counters never animate.
class KsMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 180);
  static const Curve curve = Curves.easeOut;

  const KsMotion._();
}
