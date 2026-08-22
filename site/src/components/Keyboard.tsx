import { motion, useReducedMotion } from 'framer-motion';
import { useEffect, useMemo, useState } from 'react';
import {
  Cap, COUNTS, MAIN, NAV, RAMP, RAMP_LABELS, bucket, capForeground, fmt,
  readableName,
} from '../lib/keyboard';

type Props = {
  /** Pixel size of one key unit. */
  unit?: number;
  gap?: number;
  /** Show the navigation cluster. Hidden on narrow viewports. */
  showNav?: boolean;
  interactive?: boolean;
  /** Ripple keys on load, as if someone were typing. */
  animate?: boolean;
  onHover?: (v: { id: string; count: number } | null) => void;
};

/**
 * The real ANSI heatmap, rendered as DOM.
 *
 * Keys reveal in a wave rather than all at once. The stagger is ordered by
 * position so it reads as a sweep across the board — a random order looks like
 * a loading glitch, and everything appearing together has no life at all.
 */
export function Keyboard({
  unit = 40,
  gap = 6,
  showNav = true,
  interactive = true,
  animate = true,
  onHover,
}: Props) {
  const reduce = useReducedMotion();
  const [hovered, setHovered] = useState<string | null>(null);

  // Sequential index across every cap, so the reveal sweeps left-to-right and
  // top-to-bottom instead of by row.
  const order = useMemo(() => {
    const map = new Map<string, number>();
    let i = 0;
    for (const row of MAIN) for (const c of row) if (!c.gap) map.set(c.id, i++);
    for (const row of NAV) for (const c of row) if (!c.gap) map.set(c.id, i++);
    return map;
  }, []);

  const setHover = (id: string | null, count: number) => {
    if (!interactive) return;
    setHovered(id);
    onHover?.(id ? { id, count } : null);
  };

  const renderCap = (cap: Cap, key: string) => {
    const w = unit * (cap.u ?? 1) + gap * ((cap.u ?? 1) - 1);
    if (cap.gap) return <div key={key} style={{ width: w, height: unit }} />;

    const count = COUNTS[cap.id] ?? 0;
    const b = bucket(count);
    const isHot = hovered === cap.id;
    const delay = reduce || !animate ? 0 : (order.get(cap.id) ?? 0) * 0.006;

    return (
      <motion.div
        key={key}
        initial={animate && !reduce ? { opacity: 0, scale: 0.94 } : false}
        whileInView={animate && !reduce ? { opacity: 1, scale: 1 } : undefined}
        viewport={{ once: true, margin: '-60px' }}
        transition={{ duration: 0.34, delay, ease: [0.23, 1, 0.32, 1] }}
        onMouseEnter={() => setHover(cap.id, count)}
        onMouseLeave={() => setHover(null, 0)}
        className="flex select-none items-center justify-center rounded-md border text-[12px] font-medium leading-none"
        style={{
          width: w,
          height: unit,
          background: RAMP[b],
          color: capForeground(b),
          borderColor: isHot ? '#7C8CF8' : '#232833',
          // transform/opacity only — these skip layout and paint.
          transition: 'border-color 140ms cubic-bezier(0.23,1,0.32,1)',
        }}
        aria-label={interactive ? `${readableName(cap.id)}: ${fmt(count)} presses` : undefined}
      >
        {cap.label}
      </motion.div>
    );
  };

  const block = (rows: Cap[][], name: string) => (
    <div className="flex flex-col" style={{ gap }}>
      {rows.map((row, r) => (
        <div key={`${name}-${r}`} className="flex" style={{ gap }}>
          {row.map((c, i) => renderCap(c, `${name}-${r}-${i}`))}
        </div>
      ))}
    </div>
  );

  return (
    <div className="flex items-start" style={{ gap: unit * 0.6 }}>
      {block(MAIN, 'main')}
      {showNav && block(NAV, 'nav')}
    </div>
  );
}

/** Discrete, labelled legend. A bare gradient bar tells the reader nothing. */
export function Legend({ compact = false }: { compact?: boolean }) {
  return (
    <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
      {RAMP.map((c, i) => (
        <div key={c} className="flex items-center gap-2">
          <div
            className="rounded border border-line"
            style={{ background: c, width: compact ? 12 : 16, height: compact ? 12 : 16 }}
          />
          <span className="text-[11px] text-ink-muted tnum">{RAMP_LABELS[i]}</span>
        </div>
      ))}
    </div>
  );
}

/**
 * Cycles a readout of the busiest keys.
 *
 * The point is to make the numbers concrete: "Space, 461,208" lands harder than
 * a coloured rectangle. Slow — this is ambient, not something to read quickly.
 */
export function KeyTicker() {
  const reduce = useReducedMotion();
  const top = useMemo(
    () =>
      Object.entries(COUNTS)
        .sort((a, b) => b[1] - a[1])
        .slice(0, 6),
    []
  );
  const [i, setI] = useState(0);

  useEffect(() => {
    if (reduce) return;
    const t = setInterval(() => setI((v) => (v + 1) % top.length), 2600);
    return () => clearInterval(t);
  }, [reduce, top.length]);

  const [id, count] = top[i];

  return (
    <div className="flex items-baseline gap-3 text-sm">
      <span className="text-ink-faint">Most pressed</span>
      <motion.span
        key={id}
        initial={reduce ? false : { opacity: 0, y: 4 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.24, ease: [0.23, 1, 0.32, 1] }}
        className="font-medium text-ink"
      >
        {readableName(id)}
      </motion.span>
      <motion.span
        key={`${id}-n`}
        initial={reduce ? false : { opacity: 0, y: 4 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.24, delay: 0.03, ease: [0.23, 1, 0.32, 1] }}
        className="tnum text-ink-muted"
      >
        {fmt(count)}
      </motion.span>
    </div>
  );
}
