import { Link } from 'react-router-dom';
import { Eyebrow, Reveal, Section } from '../components/ui';

/**
 * Not a legal template.
 *
 * KeySense collects nothing remotely, so a conventional policy full of
 * third-party processors and data-transfer clauses would be dishonest padding.
 * This is a plain statement of what the software does, including what it
 * cannot protect.
 */
export default function Privacy() {
  return (
    <>
      <Section className="pb-6 pt-16 md:pt-24">
        <Reveal>
          <Eyebrow>Privacy policy</Eyebrow>
          <h1 className="mt-4 max-w-3xl text-balance text-4xl font-semibold leading-[1.1] tracking-[-0.03em] md:text-[52px]">
            KeySense has no servers, so this is short.
          </h1>
          <p className="mt-6 max-w-2xl text-[17px] leading-relaxed text-ink-muted">
            Everything KeySense records stays on your computer. There is no
            account, no sync, no analytics, and no network code in the
            application at all. Nothing to transmit means nothing to promise
            about transmission.
          </p>
          <p className="mt-4 text-sm text-ink-faint">Last updated 22 August 2026</p>
        </Reveal>
      </Section>

      <Section className="py-10">
        <div className="grid gap-px overflow-hidden rounded-[10px] border border-line bg-line md:grid-cols-2">
          <Reveal>
            <div className="h-full bg-surface p-7 md:p-9">
              <div className="flex items-center gap-2.5">
                <span className="h-1.5 w-1.5 rounded-full bg-accent" />
                <Eyebrow>Stored on your PC</Eyebrow>
              </div>
              <ul className="mt-6 divide-y divide-line">
                {[
                  ['Key press counts', 'How many times each key was pressed, by position'],
                  ['Shortcut counts', 'Counters only, such as Ctrl+C → 4,812'],
                  ['Session times', 'Start, end, and active typing duration'],
                  ['Application names', 'Executable path of the foreground program'],
                  ['Aggregate timing', 'Per session and per day only'],
                ].map(([k, v]) => (
                  <li key={k} className="py-3.5">
                    <div className="text-[15px]">{k}</div>
                    <div className="mt-0.5 text-[13px] text-ink-faint">{v}</div>
                  </li>
                ))}
              </ul>
            </div>
          </Reveal>

          <Reveal delay={0.06}>
            <div className="h-full bg-surface p-7 md:p-9">
              <div className="flex items-center gap-2.5">
                <span className="h-1.5 w-1.5 rounded-full border border-ink-faint" />
                <Eyebrow>Never collected</Eyebrow>
              </div>
              <ul className="mt-6 divide-y divide-line">
                {[
                  ['Anything you typed', 'No characters, words, passwords or code'],
                  ['The order keys were pressed', 'Sequence is what makes text reconstructable'],
                  ['Individual keystroke timings', 'Inter-key intervals can identify a person'],
                  ['Window titles, document names', 'Never read at all'],
                  ['Clipboard contents', 'Never accessed'],
                  ['Screenshots', 'Never taken'],
                ].map(([k, v]) => (
                  <li key={k} className="py-3.5">
                    <div className="text-[15px] text-ink-muted">{k}</div>
                    <div className="mt-0.5 text-[13px] text-ink-faint">{v}</div>
                  </li>
                ))}
              </ul>
            </div>
          </Reveal>
        </div>
      </Section>

      <Section className="py-10">
        <Reveal>
          <h2 className="text-2xl font-semibold tracking-[-0.02em] md:text-3xl">
            What KeySense cannot do
          </h2>
          <p className="mt-4 max-w-2xl text-[16px] leading-relaxed text-ink-muted">
            A tool that only advertises its strengths should not be trusted with
            your keyboard. These are the real limits.
          </p>
        </Reveal>

        <div className="mt-10 space-y-px overflow-hidden rounded-[10px] border border-line bg-line">
          {[
            [
              'It cannot see input to elevated applications',
              'KeySense runs without administrator privilege by design. Windows therefore does not deliver it keystrokes typed into apps running as administrator, into UAC prompts, or into the sign-in screen. Those presses are missing from your statistics — not hidden, genuinely absent.',
            ],
            [
              'Excluding an application is not complete protection',
              'You can exclude apps so nothing is recorded while they are in front, and there are presets for password managers. But passwords are also typed into browsers, remote-desktop prompts and installers. Exclusions reduce exposure; they do not eliminate it.',
            ],
            [
              'The database is not encrypted',
              'Anything running under your Windows account can read it, exactly as KeySense does. This is deliberate: an inspectable schema is stronger evidence for the privacy claim than an opaque blob you have to trust. The contents are key counts and application names.',
            ],
            [
              'Estimates are estimates',
              'WPM from everyday typing is not comparable to a typing test, and is hidden below thirty seconds of activity because short samples produce nonsense. Correction ratio measures revision, not mistakes.',
            ],
          ].map(([title, body], i) => (
            <Reveal key={title} delay={i * 0.05}>
              <div className="bg-surface p-7 md:p-8">
                <h3 className="text-[17px] font-semibold">{title}</h3>
                <p className="mt-2.5 max-w-3xl text-[15px] leading-relaxed text-ink-muted">
                  {body}
                </p>
              </div>
            </Reveal>
          ))}
        </div>
      </Section>

      <Section className="py-10 pb-24">
        <div className="grid gap-10 md:grid-cols-2">
          <Reveal>
            <h2 className="text-2xl font-semibold tracking-[-0.02em]">Your control</h2>
            <ul className="mt-5 space-y-3 text-[15px] leading-relaxed text-ink-muted">
              <li>
                <strong className="font-medium text-ink">Export everything</strong> as
                JSON from the Privacy screen. Data portability, not a feature.
              </li>
              <li>
                <strong className="font-medium text-ink">Delete anything</strong> — today,
                a date range, one application, or all of it. Full deletion is
                verified rather than assumed, and reports what it removed.
              </li>
              <li>
                <strong className="font-medium text-ink">Pause at any time</strong> from
                the tray. Private mode keeps counting keys but records no
                application at all.
              </li>
              <li>
                <strong className="font-medium text-ink">Uninstall cleanly.</strong> The
                uninstaller asks whether to delete your statistics and keeps
                them if you say no.
              </li>
            </ul>
          </Reveal>

          <Reveal delay={0.06}>
            <h2 className="text-2xl font-semibold tracking-[-0.02em]">Where it lives</h2>
            <p className="mt-5 text-[15px] leading-relaxed text-ink-muted">
              Your database and logs sit in your own profile folder:
            </p>
            <div className="mt-4 overflow-x-auto rounded-md border border-line bg-inset px-4 py-3">
              <code className="whitespace-nowrap text-[13px] text-ink-muted">
                %APPDATA%\KeySense\KeySense\
              </code>
            </div>
            <p className="mt-4 text-[15px] leading-relaxed text-ink-muted">
              Yours to inspect, back up, or delete by hand. The logs contain no
              key data and no application paths, which is what makes them safe
              to paste into a bug report.
            </p>
            <p className="mt-6 text-[15px] leading-relaxed text-ink-muted">
              Questions about any of this?{' '}
              <Link to="/contact" className="text-accent hover:text-ink">
                Get in touch
              </Link>
              .
            </p>
          </Reveal>
        </div>
      </Section>
    </>
  );
}
