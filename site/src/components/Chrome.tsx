import { motion, useReducedMotion, useScroll, useTransform } from 'framer-motion';
import { useEffect, useState } from 'react';
import { Link, NavLink, useLocation } from 'react-router-dom';
import { GitHubMark, WindowsMark } from './ui';
import { REPO_URL, startDownload } from '../lib/download';

const LINKS = [
  { to: '/', label: 'Home' },
  { to: '/about', label: 'About' },
  { to: '/privacy', label: 'Privacy' },
  { to: '/contact', label: 'Contact' },
];

export function Nav() {
  const { scrollY } = useScroll();
  const [solid, setSolid] = useState(false);

  // Concise arrow is correct here: scrollY.on() returns an unsubscribe
  // function, which is exactly what an effect cleanup should be. Contrast
  // ScrollToTop below, where returning the call's result was a bug.
  useEffect(() => scrollY.on('change', (v) => setSolid(v > 24)), [scrollY]);

  return (
    <header
      className={`sticky top-0 z-50 border-b transition-colors duration-200 ${
        solid
          ? 'border-line bg-canvas/85 backdrop-blur-md'
          : 'border-transparent bg-transparent'
      }`}
    >
      <div className="mx-auto flex h-16 max-w-content items-center gap-6 px-6">
        <Link to="/" className="flex items-center gap-2.5">
          <Mark />
          <span className="text-[15px] font-semibold tracking-tight">KeySense</span>
        </Link>

        <nav className="ml-4 hidden items-center gap-1 md:flex">
          {LINKS.map((l) => (
            <NavLink
              key={l.to}
              to={l.to}
              end={l.to === '/'}
              className={({ isActive }) =>
                `rounded-md px-3 py-1.5 text-sm transition-colors duration-150 ${
                  isActive ? 'text-ink' : 'text-ink-muted hover:text-ink'
                }`
              }
            >
              {l.label}
            </NavLink>
          ))}
        </nav>

        <div className="ml-auto flex items-center gap-2">
          <a
            href={REPO_URL}
            target="_blank"
            rel="noreferrer noopener"
            className="press hidden items-center gap-2 rounded-md px-3 py-1.5 text-sm text-ink-muted hover:text-ink sm:flex"
          >
            <GitHubMark />
            Source
          </a>
          <button
            onClick={startDownload}
            className="press inline-flex items-center gap-2 rounded-md bg-accent px-3.5 py-2 text-sm font-semibold text-canvas hover:bg-[#8f9dff]"
          >
            <WindowsMark className="h-3.5 w-3.5" />
            Download
          </button>
        </div>
      </div>
    </header>
  );
}

/**
 * The wordmark: a key cap whose face carries three ascending bars — a keyboard
 * row read as a bar chart. Deliberately not an eye, magnifier or crosshair;
 * this product cannot afford to look like surveillance software.
 */
export function Mark({ size = 22 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 32 32" aria-hidden>
      <rect x="2.5" y="2.5" width="27" height="27" rx="7" fill="#7C8CF8" />
      <rect x="10" y="18" width="3" height="4.6" rx="1.5" fill="#0F1115" />
      <rect x="14.5" y="15" width="3" height="7.6" rx="1.5" fill="#0F1115" />
      <rect x="19" y="11.6" width="3" height="11" rx="1.5" fill="#0F1115" />
    </svg>
  );
}

/** Ambient wash. Parallaxes very slightly — enough to feel alive, not enough to notice. */
export function Aurora() {
  const reduce = useReducedMotion();
  const { scrollY } = useScroll();
  const y = useTransform(scrollY, [0, 700], [0, reduce ? 0 : 70]);

  return (
    <motion.div
      style={{ y }}
      aria-hidden
      className="aurora pointer-events-none absolute inset-x-0 top-0 h-[720px]"
    />
  );
}

export function Footer() {
  const year = new Date().getFullYear();
  return (
    <footer className="border-t border-line px-6 py-12">
      <div className="mx-auto flex max-w-content flex-col gap-8 md:flex-row md:items-start md:justify-between">
        <div className="max-w-xs">
          <div className="flex items-center gap-2.5">
            <Mark size={20} />
            <span className="text-sm font-semibold">KeySense</span>
          </div>
          <p className="mt-3 text-sm leading-relaxed text-ink-faint">
            Keyboard analytics for Windows that counts keystrokes without
            recording text. Open source, offline, yours.
          </p>
        </div>

        <div className="flex gap-12">
          <FooterCol
            title="Product"
            items={[
              { label: 'Overview', to: '/' },
              { label: 'Privacy', to: '/privacy' },
              { label: 'About', to: '/about' },
              { label: 'Contact', to: '/contact' },
            ]}
          />
          <FooterCol
            title="Project"
            items={[
              { label: 'Source', href: REPO_URL },
              { label: 'Releases', href: `${REPO_URL}/releases` },
              { label: 'Issues', href: `${REPO_URL}/issues` },
              { label: 'Licence', href: `${REPO_URL}/blob/main/LICENSE` },
            ]}
          />
        </div>
      </div>

      <div className="mx-auto mt-12 flex max-w-content flex-col gap-2 border-t border-line pt-6 text-xs text-ink-faint md:flex-row md:items-center md:justify-between">
        <span>© {year} KeySense. MIT licensed.</span>
        <span>Built for people who want their own data. Nothing leaves your PC.</span>
      </div>
    </footer>
  );
}

function FooterCol({
  title,
  items,
}: {
  title: string;
  items: { label: string; to?: string; href?: string }[];
}) {
  return (
    <div>
      <div className="text-[11px] font-medium uppercase tracking-[0.12em] text-ink-faint">
        {title}
      </div>
      <ul className="mt-4 space-y-2.5">
        {items.map((i) => (
          <li key={i.label}>
            {i.to ? (
              <Link
                to={i.to}
                className="text-sm text-ink-muted transition-colors duration-150 hover:text-ink"
              >
                {i.label}
              </Link>
            ) : (
              <a
                href={i.href}
                target="_blank"
                rel="noreferrer noopener"
                className="text-sm text-ink-muted transition-colors duration-150 hover:text-ink"
              >
                {i.label}
              </a>
            )}
          </li>
        ))}
      </ul>
    </div>
  );
}

/** Routes should start at the top; a router does not do this by default. */
export function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    // Block body, not a concise arrow. `() => window.scrollTo(0, 0)` returns
    // whatever scrollTo returns, and React treats an effect's return value as
    // a cleanup function — if it is not undefined, React calls it, throws
    // "destroy is not a function", and unmounts the entire tree.
    window.scrollTo(0, 0);
  }, [pathname]);
  return null;
}
