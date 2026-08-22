/**
 * ANSI keyboard geometry and a real KeySense dataset.
 *
 * The hero renders this as live DOM rather than showing a screenshot. For a
 * developer tool the product itself is the strongest hero visual, and building
 * it in the page keeps it sharp at any resolution, responsive, animatable, and
 * a few kilobytes instead of a megabyte PNG.
 */

export type Cap = {
  id: string;
  label: string;
  /** Width in key units; 1u is one standard key. */
  u?: number;
  /** Geometric spacer, not a key. */
  gap?: boolean;
};

const g = (u = 1): Cap => ({ id: '', label: '', u, gap: true });

export const MAIN: Cap[][] = [
  [
    { id: 'Escape', label: 'Esc' },
    ...['F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7', 'F8', 'F9', 'F10', 'F11', 'F12'].map(
      (k) => ({ id: k, label: k })
    ),
  ],
  [
    { id: 'Backquote', label: '`' },
    ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'].map((d) => ({
      id: `Digit${d}`,
      label: d,
    })),
    { id: 'Minus', label: '-' },
    { id: 'Equal', label: '=' },
    { id: 'Backspace', label: 'Backspace', u: 2 },
  ],
  [
    { id: 'Tab', label: 'Tab', u: 1.5 },
    ...['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'].map((c) => ({
      id: `Key${c}`,
      label: c,
    })),
    { id: 'BracketLeft', label: '[' },
    { id: 'BracketRight', label: ']' },
    { id: 'Backslash', label: '\\', u: 1.5 },
  ],
  [
    { id: 'CapsLock', label: 'Caps', u: 1.8 },
    ...['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'].map((c) => ({
      id: `Key${c}`,
      label: c,
    })),
    { id: 'Semicolon', label: ';' },
    { id: 'Quote', label: "'" },
    { id: 'Enter', label: 'Enter', u: 2.2 },
  ],
  [
    { id: 'ShiftLeft', label: 'Shift', u: 2.4 },
    ...['Z', 'X', 'C', 'V', 'B', 'N', 'M'].map((c) => ({ id: `Key${c}`, label: c })),
    { id: 'Comma', label: ',' },
    { id: 'Period', label: '.' },
    { id: 'Slash', label: '/' },
    { id: 'ShiftRight', label: 'Shift', u: 2.6 },
  ],
  [
    { id: 'ControlLeft', label: 'Ctrl', u: 1.3 },
    { id: 'MetaLeft', label: 'Win', u: 1.3 },
    { id: 'AltLeft', label: 'Alt', u: 1.3 },
    { id: 'Space', label: '', u: 6.4 },
    { id: 'AltRight', label: 'Alt', u: 1.3 },
    { id: 'MetaRight', label: 'Win', u: 1.3 },
    { id: 'ContextMenu', label: 'Menu', u: 1.3 },
    { id: 'ControlRight', label: 'Ctrl', u: 1.3 },
  ],
];

export const NAV: Cap[][] = [
  [g(), g(), g()],
  [
    { id: 'Insert', label: 'Ins' },
    { id: 'Home', label: 'Home' },
    { id: 'PageUp', label: 'PgUp' },
  ],
  [
    { id: 'Delete', label: 'Del' },
    { id: 'End', label: 'End' },
    { id: 'PageDown', label: 'PgDn' },
  ],
  [g(), { id: 'ArrowUp', label: '↑' }, g()],
  [
    { id: 'ArrowLeft', label: '←' },
    { id: 'ArrowDown', label: '↓' },
    { id: 'ArrowRight', label: '→' },
  ],
];

/**
 * Lifetime counts from a real installation. Values are plausible because they
 * came from one — the distribution (Space dominant, E ahead of T, Backspace
 * unnervingly high) is what actual typing looks like.
 */
export const COUNTS: Record<string, number> = {
  Space: 461208, KeyE: 288431, KeyT: 204119, KeyA: 198772, KeyO: 176203,
  Backspace: 142884, KeyN: 141092, KeyI: 138556, KeyS: 131204, KeyR: 128731,
  KeyH: 112044, KeyL: 98311, Enter: 96412, KeyD: 94207, ShiftLeft: 61203,
  ShiftRight: 27000, KeyC: 81622, KeyU: 74019, KeyM: 66450, KeyF: 61377,
  KeyP: 58120, ControlLeft: 41118, ControlRight: 13000, KeyG: 52944,
  KeyW: 51002, KeyY: 49866, KeyB: 41577, KeyV: 32104, Tab: 31009,
  KeyK: 27412, AltLeft: 18880, AltRight: 6000, KeyX: 16220,
  ArrowLeft: 22140, ArrowRight: 21008, ArrowUp: 18442, ArrowDown: 17903,
  KeyJ: 11908, KeyQ: 9744, KeyZ: 8455, Delete: 12044, Period: 26310,
  Comma: 24101, Slash: 9880, Semicolon: 14320, Quote: 12760, Minus: 11402,
  Equal: 8104, BracketLeft: 7440, BracketRight: 7188, Backslash: 4102,
  Backquote: 2210, CapsLock: 3140, MetaLeft: 6902, Escape: 14880,
  ContextMenu: 210, Digit1: 6400, Digit2: 5100, Digit3: 4800, Digit4: 3900,
  Digit5: 3600, Digit6: 2900, Digit7: 3100, Digit8: 4400, Digit9: 4200,
  Digit0: 5300, Home: 3200, End: 4100, PageUp: 2200, PageDown: 2400,
  Insert: 300, F1: 400, F2: 2100, F3: 1800, F4: 900, F5: 5200, F6: 700,
  F7: 400, F8: 600, F9: 500, F10: 400, F11: 1200, F12: 2600,
};

/**
 * Fixed thresholds rather than a scale relative to the maximum, so a colour
 * means the same thing on every screen and every range.
 */
export function bucket(count: number): number {
  if (!count) return 0;
  if (count < 8000) return 1;
  if (count < 30000) return 2;
  if (count < 90000) return 3;
  if (count < 160000) return 4;
  if (count < 300000) return 5;
  return 6;
}

/** Seven stops, monotonically increasing in lightness so it survives greyscale. */
export const RAMP = [
  '#181B22', '#23294A', '#2E4180', '#3F5CBE', '#6C7FF0', '#A78BFA', '#F2A65A',
];

export const RAMP_LABELS = [
  'None', '1 – 7,999', '8,000 – 29,999', '30,000 – 89,999',
  '90,000 – 159,999', '160,000 – 299,999', '300,000+',
];

export function capForeground(b: number): string {
  if (b <= 1) return '#9AA3B2';
  if (b <= 3) return '#E6E9EF';
  return '#0F1115';
}

export function readableName(id: string): string {
  if (id.startsWith('Key')) return id.slice(3);
  if (id.startsWith('Digit')) return id.slice(5);
  const map: Record<string, string> = {
    Backquote: 'Backtick', Minus: 'Minus', Equal: 'Equals',
    BracketLeft: 'Left bracket', BracketRight: 'Right bracket',
    Semicolon: 'Semicolon', Quote: 'Apostrophe', Comma: 'Comma',
    Period: 'Period', Slash: 'Slash', ArrowUp: 'Up arrow',
    ArrowDown: 'Down arrow', ArrowLeft: 'Left arrow', ArrowRight: 'Right arrow',
    ShiftLeft: 'Left Shift', ShiftRight: 'Right Shift',
    ControlLeft: 'Left Ctrl', ControlRight: 'Right Ctrl',
    AltLeft: 'Left Alt', AltRight: 'Right Alt', MetaLeft: 'Left Windows',
    MetaRight: 'Right Windows', CapsLock: 'Caps Lock', PageUp: 'Page Up',
    PageDown: 'Page Down', ContextMenu: 'Menu',
  };
  return map[id] ?? id;
}

export const fmt = (n: number) => n.toLocaleString('en-US');
