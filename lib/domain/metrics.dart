/// The product's derived metrics, implemented exactly as defined in PRD §8.
///
/// These live in one place because PRD principle P4 requires every number to
/// have a single written definition — the UI tooltips, the tests, and these
/// functions must never drift apart.
library;

class Metrics {
  const Metrics._();

  /// Standard gross-words convention: five characters to a word, spaces
  /// included, corrections not subtracted.
  static double estimatedWords(int characterLikePresses) =>
      characterLikePresses / 5.0;

  /// Below this much active typing, WPM is not reported.
  ///
  /// Short denominators produce meaningless spikes — three keys in 400 ms
  /// extrapolates to a nonsense number — so the UI shows an em dash instead
  /// (PRD §8.5).
  static const int minActiveMsForWpm = 30000;

  /// Estimated words per minute, or null when there is too little activity to
  /// report honestly.
  static double? estimatedWpm({
    required int characterLikePresses,
    required int activeTypingMs,
  }) {
    if (activeTypingMs < minActiveMsForWpm) return null;
    return estimatedWords(characterLikePresses) / (activeTypingMs / 60000.0);
  }

  /// Correction keys as a share of character keys.
  ///
  /// The denominator deliberately excludes the correction presses themselves,
  /// so heavy-deletion sessions can exceed 1.0. That is correct: it means more
  /// was deleted than was typed.
  ///
  /// Never label this "accuracy" — Backspace does not prove an error occurred.
  static double correctionRatio({
    required int correctionPresses,
    required int characterLikePresses,
  }) =>
      correctionPresses / (characterLikePresses < 1 ? 1 : characterLikePresses);

  /// Keys per minute over active typing time. Unlike WPM this counts every
  /// key, so it is meaningful for non-prose work such as coding.
  static double? keysPerMinute({
    required int totalPresses,
    required int activeTypingMs,
  }) {
    if (activeTypingMs < minActiveMsForWpm) return null;
    return totalPresses / (activeTypingMs / 60000.0);
  }
}
