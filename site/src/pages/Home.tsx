import { motion, useReducedMotion } from 'framer-motion';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Aurora } from '../components/Chrome';
import { Keyboard, KeyTicker, Legend } from '../components/Keyboard';
import {
  DownloadButton, Eyebrow, GhostButton, GitHubMark, Reveal, Section, Stat,
} from '../components/ui';
import { REPO_URL, SHA256 } from '../lib/download';
import { fmt, readableName } from '../lib/keyboard';

export default function Home() {
  return (
    <>
      <Hero />
      <TrustStrip />
      <Problem />
      <HowItWorks />
      <Numbers />
      <PrivacyPitch />
      <FinalCta />
    </>
  );
}

function Hero() {
  const reduce = useReducedMotion();
  const [hover, setHover] = useState<{ id: string; count: number } | null>(null);

  return (
    <div className="relative overflow-hidden grain">
      <Aurora />

      <div className="relative mx-auto max-w-content px-6 pb-8 pt-20 md:pt-28">
        {/* Centred composition. Side-by-side hero layouts read as generic SaaS;
            for a tool, the product belongs directly under the claim. */}
        <div className="mx-auto flex max-w-3xl flex-col items-center text-center">
          <motion.a
            href={`${REPO_URL}/releases`}
            target="_blank"
            rel="noreferrer noopener"
            initial={reduce ? false : { opacity: 0, y: -6 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
            className="press mb-7 inline-flex items-center gap-2 rounded-full border border-line-strong bg-surface/60 px-3.5 py-1.5 text-xs text-ink-muted hover:text-ink"
          >
            <span className="h-1.5 w-1.5 rounded-full bg-good" />
            v1.0 is out — now open source
          </motion.a>

          <motion.h1
            initial={reduce ? false : { opacity: 0, y: 14 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.55, delay: 0.05, ease: [0.23, 1, 0.32, 1] }}
            className="text-balance text-4xl font-semibold leading-[1.08] tracking-[-0.03em] md:text-[62px]"
          >
            Measures how you type.
            <br />
            <span className="text-ink-muted">Never what you type.</span>
          </motion.h1>

          <motion.p
            initial={reduce ? false : { opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.55, delay: 0.12, ease: [0.23, 1, 0.32, 1] }}
            className="mt-6 max-w-xl text-pretty text-[17px] leading-relaxed text-ink-muted"
          >
            KeySense counts every keystroke and turns it into a picture of how
            you actually work — without ever recording a single word. Runs
            offline. Stores counters, not content.
          </motion.p>

          <motion.div
            initial={reduce ? false : { opacity: 0, y: 12 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.55, delay: 0.19, ease: [0.23, 1, 0.32, 1] }}
            className="mt-9 flex flex-col items-center gap-4 sm:flex-row"
          >
            <DownloadButton />
            <GhostButton href={REPO_URL}>
              <GitHubMark />
              View source
            </GhostButton>
          </motion.div>
        </div>

        {/* The product itself, live in the DOM. */}
        <motion.div
          initial={reduce ? false : { opacity: 0, y: 24 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.7, delay: 0.28, ease: [0.23, 1, 0.32, 1] }}
          className="mt-16 md:mt-20"
        >
          <div className="card overflow-hidden p-4 shadow-[0_40px_120px_-40px_rgba(124,140,248,0.35)] md:p-7">
            <div className="mb-5 flex flex-wrap items-center justify-between gap-3">
              <div className="flex flex-col gap-1">
                <Eyebrow>Presses per key · lifetime</Eyebrow>
                <div className="text-sm text-ink-muted">
                  {hover ? (
                    <span className="text-ink">
                      {readableName(hover.id)}{' '}
                      <span className="tnum text-ink-muted">{fmt(hover.count)}</span>
                    </span>
                  ) : (
                    'Hover a key for its count'
                  )}
                </div>
              </div>
              <KeyTicker />
            </div>

            <div className="overflow-x-auto rounded-md bg-inset p-5 md:p-7">
              <div className="hidden md:block">
                <Keyboard unit={40} onHover={setHover} />
              </div>
              <div className="md:hidden">
                <Keyboard unit={26} gap={4} showNav={false} onHover={setHover} />
              </div>
            </div>

            <div className="mt-5">
              <Legend compact />
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}

/**
 * For an individual tool, hard numbers build more credibility than a row of
 * company logos it does not have.
 */
function TrustStrip() {
  return (
    <div className="border-y border-line bg-surface/40">
      <div className="mx-auto grid max-w-content grid-cols-2 gap-8 px-6 py-10 md:grid-cols-4">
        <Reveal delay={0}>
          <Stat value="0" label="Bytes of your text stored" />
        </Reveal>
        <Reveal delay={0.05}>
          <Stat value="0" label="Network requests, ever" />
        </Reveal>
        <Reveal delay={0.1}>
          <Stat value="11.5 MB" label="Installer, no dependencies" />
        </Reveal>
        <Reveal delay={0.15}>
          <Stat value="MIT" label="Open source licence" />
        </Reveal>
      </div>
    </div>
  );
}

/** Problem-first. It is the strongest way to open, and this product has a real one. */
function Problem() {
  return (
    <Section>
      <div className="grid gap-14 md:grid-cols-[0.85fr_1fr] md:gap-20">
        <Reveal>
          <Eyebrow>The problem</Eyebrow>
          <h2 className="mt-4 text-balance text-3xl font-semibold leading-tight tracking-[-0.02em] md:text-[40px]">
            Measuring your typing usually means recording it.
          </h2>
        </Reveal>

        <Reveal delay={0.08} className="space-y-5 text-[16px] leading-relaxed text-ink-muted">
          <p>
            Typing is the highest-frequency thing most people do with a computer,
            and almost nobody has any data about it. How much did you actually
            write today? How much of that hour was writing, and how much was
            staring? Is your correction rate climbing?
          </p>
          <p>
            Typing tests do not answer this. They measure a controlled
            two-minute performance that has little to do with real work.
          </p>
          <p className="text-ink">
            The tools that could answer it have a worse problem: to measure
            typing, the obvious approach is to record what was typed. That makes
            the tool a keylogger — and nobody sane installs one to satisfy a
            curiosity about their own Backspace habit.
          </p>
          <p>
            So the space sits empty. The measurement is easy. Doing it in a form
            a reasonable person would accept is the hard part.
          </p>
        </Reveal>
      </div>
    </Section>
  );
}

const STEPS = [
  {
    n: '01',
    title: 'It counts, it does not read',
    body:
      'Keystrokes are reduced to counters the moment they arrive. KeySense knows E was pressed 288,431 times. It has no idea what words those E’s were part of, in what order, or in which document.',
  },
  {
    n: '02',
    title: 'Holding a key counts once',
    body:
      'Windows delivers a held key thirty times a second. Counting those would turn two seconds on Backspace into sixty corrections and quietly wreck every metric. KeySense collapses repeats and keeps hold duration separately.',
  },
  {
    n: '03',
    title: 'Sessions end when you stop',
    body:
      'A session closes after two minutes of quiet — timed from your last keystroke, not from when the timer expired — and when your PC locks or sleeps. An overnight sleep never becomes a nine-hour typing marathon.',
  },
  {
    n: '04',
    title: 'Every number has a definition',
    body:
      'Active typing time means gaps of five seconds or less. WPM is hidden below thirty seconds of activity because short samples produce nonsense. Correction ratio is never called accuracy — Backspace does not prove a mistake.',
  },
];

function HowItWorks() {
  return (
    <Section className="border-t border-line">
      <Reveal>
        <Eyebrow>How it works</Eyebrow>
        <h2 className="mt-4 max-w-2xl text-balance text-3xl font-semibold leading-tight tracking-[-0.02em] md:text-[40px]">
          The decisions that make the numbers mean something.
        </h2>
      </Reveal>

      <div className="mt-14 grid gap-px overflow-hidden rounded-[10px] border border-line bg-line md:grid-cols-2">
        {STEPS.map((s, i) => (
          <Reveal key={s.n} delay={i * 0.06}>
            <div className="h-full bg-surface p-7 md:p-9">
              <div className="tnum text-[11px] font-medium tracking-[0.12em] text-accent">
                {s.n}
              </div>
              <h3 className="mt-4 text-lg font-semibold">{s.title}</h3>
              <p className="mt-3 text-[15px] leading-relaxed text-ink-muted">{s.body}</p>
            </div>
          </Reveal>
        ))}
      </div>
    </Section>
  );
}

const METRICS = [
  ['Keyboard heatmap', 'Your whole keyboard, coloured by how hard each key works.'],
  ['Typing sessions', 'Detected automatically. No timer to start or stop.'],
  ['Active typing time', 'Time spent typing, not time the document was open.'],
  ['Estimated WPM', 'From real work — and labelled an estimate, because it is.'],
  ['Correction ratio', 'How much you revise. Explicitly not called accuracy.'],
  ['Per application', 'Which programs eat your keyboard. By executable, not document.'],
  ['Shortcut counts', 'How many times you really pressed Ctrl+C this month.'],
  ['Share card', 'A composed image of your stats, if you want to show someone.'],
];

function Numbers() {
  return (
    <Section className="border-t border-line">
      <div className="grid gap-14 md:grid-cols-[1fr_1.1fr] md:gap-20">
        <Reveal>
          <Eyebrow>What you get</Eyebrow>
          <h2 className="mt-4 text-balance text-3xl font-semibold leading-tight tracking-[-0.02em] md:text-[40px]">
            Eight honest numbers, not a productivity score.
          </h2>
          <p className="mt-6 text-[16px] leading-relaxed text-ink-muted">
            KeySense reports what happened. It does not grade you, gamify your
            day, or invent a composite metric out of numbers that do not belong
            together.
          </p>
          <p className="mt-4 text-[16px] leading-relaxed text-ink-muted">
            Every figure carries a one-sentence definition in the app, next to
            the number. If it cannot be explained, it does not ship.
          </p>
        </Reveal>

        <div className="grid gap-px overflow-hidden rounded-[10px] border border-line bg-line sm:grid-cols-2">
          {METRICS.map(([title, body], i) => (
            <Reveal key={title} delay={i * 0.04}>
              <div className="h-full bg-surface p-5">
                <h3 className="text-[15px] font-semibold">{title}</h3>
                <p className="mt-1.5 text-[13px] leading-relaxed text-ink-faint">{body}</p>
              </div>
            </Reveal>
          ))}
        </div>
      </div>
    </Section>
  );
}

function PrivacyPitch() {
  return (
    <Section className="border-t border-line">
      <div className="grid gap-14 md:grid-cols-2 md:gap-20">
        <Reveal>
          <Eyebrow>Why you can believe it</Eyebrow>
          <h2 className="mt-4 text-balance text-3xl font-semibold leading-tight tracking-[-0.02em] md:text-[40px]">
            Do not trust us. Open the database.
          </h2>
          <div className="mt-6 space-y-5 text-[16px] leading-relaxed text-ink-muted">
            <p>
              KeySense stores a plain SQLite file in your own AppData folder.
              Open it with any SQLite browser.
            </p>
            <p className="text-ink">
              You will find integer counters and a schema with nowhere to put a
              sentence. That is the whole verification. It takes about thirty
              seconds and requires trusting nobody.
            </p>
            <p>
              This is also why it is not encrypted — encryption would replace a
              schema you can inspect with a blob you have to take on faith.
            </p>
          </div>
          <Link
            to="/privacy"
            className="press mt-8 inline-flex items-center gap-2 text-sm font-medium text-accent hover:text-ink"
          >
            Read the full privacy model →
          </Link>
        </Reveal>

        <Reveal delay={0.08}>
          <div className="card overflow-hidden">
            <div className="border-b border-line px-5 py-3">
              <Eyebrow>Never stored</Eyebrow>
            </div>
            <ul className="divide-y divide-line">
              {[
                'Anything you typed',
                'The order keys were pressed in',
                'Individual keystroke timings',
                'Window titles and document names',
                'Clipboard contents',
                'Screenshots',
              ].map((t) => (
                <li key={t} className="flex items-center gap-3 px-5 py-3.5">
                  <span className="h-px w-2.5 bg-ink-faint" />
                  <span className="text-[15px] text-ink-muted">{t}</span>
                </li>
              ))}
            </ul>
            <div className="border-t border-line bg-inset px-5 py-4">
              <p className="text-[13px] leading-relaxed text-ink-faint">
                Two of these are enforced by the build itself: the release fails
                if the code contains a call that reads window titles, or one that
                injects keystrokes.
              </p>
            </div>
          </div>
        </Reveal>
      </div>
    </Section>
  );
}

function FinalCta() {
  return (
    <div className="relative overflow-hidden border-t border-line bg-surface/40 grain">
      <div className="aurora pointer-events-none absolute inset-0 opacity-70" />
      <div className="relative mx-auto max-w-content px-6 py-24 text-center md:py-32">
        <Reveal>
          <h2 className="text-balance text-3xl font-semibold leading-tight tracking-[-0.02em] md:text-[44px]">
            Find out how you actually type.
          </h2>
          <p className="mx-auto mt-5 max-w-lg text-[17px] leading-relaxed text-ink-muted">
            Install it, enable tracking, forget about it. Come back in a week to
            a picture of your own keyboard.
          </p>
          <div className="mt-10 flex justify-center">
            <DownloadButton />
          </div>
          <p className="mx-auto mt-8 max-w-md break-all text-[11px] leading-relaxed text-ink-faint tnum">
            SHA-256 {SHA256.toLowerCase()}
          </p>
        </Reveal>
      </div>
    </div>
  );
}
