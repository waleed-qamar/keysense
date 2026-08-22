import { Eyebrow, GitHubMark, Reveal, Section } from '../components/ui';
import { ISSUES_URL, REPO_URL } from '../lib/download';

const EMAIL = 'hello@keysense.app';

/**
 * No contact form.
 *
 * A form needs a backend, and the whole pitch is that this project runs no
 * servers. Routing people to the issue tracker and an email address is honest,
 * and for an open-source tool it is also where the useful conversation happens.
 */
export default function Contact() {
  return (
    <>
      <Section className="pb-6 pt-16 md:pt-24">
        <Reveal>
          <Eyebrow>Contact</Eyebrow>
          <h1 className="mt-4 max-w-3xl text-balance text-4xl font-semibold leading-[1.1] tracking-[-0.03em] md:text-[52px]">
            Bugs, questions, and disagreements welcome.
          </h1>
          <p className="mt-6 max-w-2xl text-[17px] leading-relaxed text-ink-muted">
            There is no contact form here, because a form needs a server and this
            project deliberately runs none. Pick whichever of these fits.
          </p>
        </Reveal>
      </Section>

      <Section className="py-10">
        <div className="grid gap-px overflow-hidden rounded-[10px] border border-line bg-line md:grid-cols-3">
          <Reveal>
            <Card
              title="Report a bug"
              body="The issue tracker is the fastest route. Include your Windows version and both log files — they contain no key data or application paths, so they are safe to paste."
              action="Open an issue"
              href={ISSUES_URL}
              icon={<GitHubMark className="h-4 w-4" />}
            />
          </Reveal>
          <Reveal delay={0.06}>
            <Card
              title="Request a feature"
              body="Document analytics, productivity reporting and finger-level analysis are all designed but unbuilt. If you want one, say so — that is genuinely how the roadmap gets decided."
              action="Start a discussion"
              href={`${REPO_URL}/discussions`}
              icon={<GitHubMark className="h-4 w-4" />}
            />
          </Reveal>
          <Reveal delay={0.12}>
            <Card
              title="Everything else"
              body="Security concerns, privacy questions, or anything you would rather not post publicly. Reasonable response times, no mailing list, no follow-up sequence."
              action={EMAIL}
              href={`mailto:${EMAIL}`}
              icon={<MailMark />}
            />
          </Reveal>
        </div>
      </Section>

      <Section className="py-10 pb-24">
        <Reveal>
          <h2 className="text-2xl font-semibold tracking-[-0.02em]">
            Before you write in
          </h2>
        </Reveal>

        <div className="mt-8 space-y-px overflow-hidden rounded-[10px] border border-line bg-line">
          {FAQ.map(([q, a], i) => (
            <Reveal key={q} delay={i * 0.04}>
              <div className="bg-surface p-6 md:p-7">
                <h3 className="text-[16px] font-semibold">{q}</h3>
                <p className="mt-2 max-w-3xl text-[15px] leading-relaxed text-ink-muted">
                  {a}
                </p>
              </div>
            </Reveal>
          ))}
        </div>
      </Section>
    </>
  );
}

const FAQ: [string, string][] = [
  [
    'Windows says the publisher is unknown. Is that expected?',
    'Yes. The installer is not code-signed yet, so SmartScreen warns on first run. Choose More info, then Run anyway. Every release publishes a SHA-256 checksum so you can verify the file you downloaded is the one that was built.',
  ],
  [
    'My antivirus flagged it.',
    'A global keyboard hook plus launch-at-sign-in is the same shape as a keylogger, so heuristic scanners sometimes flag it. That is the honest reason. The source is public, the binary is built from it, and there is no network code to send anything anywhere.',
  ],
  [
    'Does it work on macOS or Linux?',
    'No. KeySense is Windows-only. The capture layer is built directly on Win32 APIs, so ports are not a small change.',
  ],
  [
    'Will it slow my typing down?',
    'No. The keyboard hook does almost nothing — it writes a small record and returns immediately, on a thread that does nothing else. That design exists because a slow hook is one Windows silently uninstalls.',
  ],
  [
    'Can I use it to monitor somebody else?',
    'It is built specifically to be bad at that. There is no hidden mode, no remote reporting, and no way to see what anyone typed. The tracking state is always visible, and it cannot be installed silently.',
  ],
];

function Card({
  title,
  body,
  action,
  href,
  icon,
}: {
  title: string;
  body: string;
  action: string;
  href: string;
  icon: React.ReactNode;
}) {
  const external = href.startsWith('http');
  return (
    <div className="flex h-full flex-col bg-surface p-7 md:p-8">
      <h3 className="text-[17px] font-semibold">{title}</h3>
      <p className="mt-3 flex-1 text-[15px] leading-relaxed text-ink-muted">{body}</p>
      <a
        href={href}
        {...(external ? { target: '_blank', rel: 'noreferrer noopener' } : {})}
        className="press mt-6 inline-flex items-center gap-2 self-start rounded-md border border-line-strong px-3.5 py-2 text-sm font-medium text-ink-muted hover:border-ink-faint hover:text-ink"
      >
        {icon}
        {action}
      </a>
    </div>
  );
}

function MailMark() {
  return (
    <svg viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth="1.4" className="h-4 w-4" aria-hidden>
      <rect x="1.5" y="3" width="13" height="10" rx="2" />
      <path d="m2 4.5 6 4.5 6-4.5" />
    </svg>
  );
}
