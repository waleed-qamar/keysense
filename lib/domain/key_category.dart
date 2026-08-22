/// Classification of a normalized key, per PRD §8.1.
///
/// Only [character] keys contribute to word estimation, and only [correction]
/// keys contribute to the correction ratio. Every other category is counted
/// individually and appears in the heatmap and per-key statistics, but is
/// deliberately excluded from the derived text metrics.
enum KeyCategory {
  /// Letters, digits, punctuation and symbols, and Space.
  character,

  /// Backspace and Delete.
  correction,

  /// Enter and Tab. Structural rather than textual, so excluded from word
  /// estimates even though they are arguably "typed".
  whitespace,

  /// Shift, Control, Alt, Meta, CapsLock.
  modifier,

  /// Arrows, Home/End, PageUp/PageDown, Insert.
  navigation,

  /// F1-F24.
  function,

  /// Escape, PrintScreen, Pause, NumLock, ScrollLock, ContextMenu, media keys.
  system,

  /// Virtual-key codes with no mapping. Counted, never discarded, so that
  /// unusual keyboards produce visible data rather than silent gaps.
  unknown;

  bool get isCharacterLike => this == KeyCategory.character;
  bool get isCorrection => this == KeyCategory.correction;
  bool get isModifier => this == KeyCategory.modifier;
}
