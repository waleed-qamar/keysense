import { motion, useReducedMotion } from 'framer-motion';
import type { ReactNode } from 'react';
import { useState } from 'react';
import { DOWNLOAD_URL, SIZE_MB, isWindows, startDownload } from '../lib/download';

/** Section that reveals once as it enters view. Never re-animates on scroll back. */
export function Reveal({
  children,
  delay = 0,
  className = '',
}: {
  children: ReactNode;
  delay?: number;
  className?: string;
}) {
  const reduce = useReducedMotion();
  return (
    <motion.div
      className={className}
      initial={reduce ? false : { opacity: 0, y: 12 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, margin: '-80px' }}
      transition={{ duration: 0.5, delay, ease: [0.23, 1, 0.32, 1] }}
    >
      {children}
    </motion.div>
  );
}

export function Eyebrow({ children }: { children: ReactNode }) {
  return (
    <div className="text-[11px] font-medium uppercase tracking-[0.12em] text-ink-faint">
      {children}
    </div>
  );
}

export function Section({
  children,
  className = '',
  id,
}: {
  children: ReactNode;
  className?: string;
  id?: string;
}) {
  return (
    <section id={id} className={`px-6 py-20 md:py-28 ${className}`}>
      <div className="mx-auto max-w-content">{children}</div>
    </section>
  );
}

/**
 * Primary download button.
 *
 * Confirms the download started. Cross-origin downloads give no completion
 * event, so the feedback is deliberately about the *start* — claiming more than
 * that would be a lie the button cannot verify.
 */
export function DownloadButton({
  size = 'lg',
  showMeta = true,
}: {
  size?: 'lg' | 'sm';
  showMeta?: boolean;
}) {
  const [started, setStarted] = useState(false);
  const windows = isWindows();

  const onClick = () => {
    startDownload();
    setStarted(true);
    window.setTimeout(() => setStarted(false), 4000);
  };

  return (
    <div className="flex flex-col items-center gap-3">
      <a
        href={DOWNLOAD_URL}
        onClick={(e) => {
          e.preventDefault();
          onClick();
        }}
        className={`press inline-flex items-center gap-2.5 rounded-lg bg-accent font-semibold text-canvas hover:bg-[#8f9dff] ${
          size === 'lg' ? 'px-6 py-3.5 text-[15px]' : 'px-4 py-2.5 text-sm'
        }`}
      >
        <WindowsMark />
        {started ? 'Download started' : 'Download for Windows'}
      </a>

      {showMeta && (
        <div className="flex flex-col items-center gap-1">
          <p className="text-xs text-ink-faint tnum">
            Free · {SIZE_MB} MB · Windows 10 &amp; 11 · No admin required
          </p>
          {!windows && (
            <p className="text-xs text-warn">
              KeySense is Windows-only. This link still works if you are grabbing
              it for another machine.
            </p>
          )}
        </div>
      )}
    </div>
  );
}

export function GhostButton({
  href,
  children,
  external = true,
}: {
  href: string;
  children: ReactNode;
  external?: boolean;
}) {
  return (
    <a
      href={href}
      {...(external ? { target: '_blank', rel: 'noreferrer noopener' } : {})}
      className="press inline-flex items-center gap-2 rounded-lg border border-line-strong px-5 py-3.5 text-[15px] font-medium text-ink-muted hover:border-ink-faint hover:text-ink"
    >
      {children}
    </a>
  );
}

export function WindowsMark({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" fill="currentColor" className={className} aria-hidden>
      <path d="M3 5.5 10.2 4.5V11.3H3V5.5ZM11.4 4.3 21 3V11.3H11.4V4.3ZM3 12.5H10.2V19.3L3 18.3V12.5ZM11.4 12.5H21V21L11.4 19.6V12.5Z" />
    </svg>
  );
}

export function GitHubMark({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 16 16" fill="currentColor" className={className} aria-hidden>
      <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82a7.4 7.4 0 0 1 2-.27c.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8Z" />
    </svg>
  );
}

/** A single hard number. Used for the trust strip. */
export function Stat({ value, label }: { value: string; label: string }) {
  return (
    <div className="flex flex-col gap-1">
      <div className="tnum text-2xl font-semibold text-ink md:text-[28px]">{value}</div>
      <div className="text-xs text-ink-faint">{label}</div>
    </div>
  );
}
