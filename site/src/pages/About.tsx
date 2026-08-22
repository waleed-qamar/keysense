import { Eyebrow, GhostButton, GitHubMark, Reveal, Section } from '../components/ui';
import { REPO_URL } from '../lib/download';

export default function About() {
  return (
    <>
      <Section className="pb-6 pt-16 md:pt-24">
        <Reveal>
          <Eyebrow>About</Eyebrow>
          <h1 className="mt-4 max-w-3xl text-balance text-4xl font-semibold leading-[1.1] tracking-[-0.03em] md:text-[52px]">
            Built because the honest version did not exist.
          </h1>
          <p className="mt-6 max-w-2xl text-[17px] leading-relaxed text-ink-muted">
            KeySense started as a straightforward question — how much do I
            actually type? — and turned into an exercise in answering it without
            building something nobody should install.
          </p>
        </Reveal>
      </Section>

      <Section className="py-10">
        <div className="grid gap-14 md:grid-cols-[0.8fr_1fr] md:gap-20">
          <Reveal>
            <h2 className="text-2xl font-semibold tracking-[-0.02em]">
              The constraint came first
            </h2>
          </Reveal>
          <Reveal delay={0.06} className="space-y-5 text-[16px] leading-relaxed text-ink-muted">
            <p>
              Most keyboard trackers work by recording keystrokes and analysing
              the text afterwards. That is the easy path, and it produces a tool
              that is indistinguishable from spyware.
            </p>
            <p className="text-ink">
              KeySense inverted it. The rule was set before any code: text must
              never exist anywhere in the pipeline. Not encrypted, not
              temporarily, not in memory longer than a few milliseconds.
            </p>
            <p>
              That constraint decided the architecture. Keystrokes become
              counters at the moment they arrive. There is no buffer of
              characters and no table that could hold a sentence — which is why
              the claim is checkable rather than merely stated.
            </p>
            <p>
              It also cost real features. Word-level analysis, document
              tracking, and anything requiring key order were all specified and
              then cut, because keeping the promise mattered more than the
              feature list.
            </p>
          </Reveal>
        </div>
      </Section>

      <Section className="py-10">
        <div className="grid gap-14 md:grid-cols-[0.8fr_1fr] md:gap-20">
          <Reveal>
            <h2 className="text-2xl font-semibold tracking-[-0.02em]">
              Why it is open source
            </h2>
          </Reveal>
          <Reveal delay={0.06} className="space-y-5 text-[16px] leading-relaxed text-ink-muted">
            <p>
              A keyboard tool asks for more trust than most software. The
              strongest answer to &ldquo;why should I believe you don&rsquo;t
              log my typing?&rdquo; is not a policy page — it is the source.
            </p>
            <p>
              There was no honest way to monetise this without weakening it.
              Subscriptions need a server. Cloud sync needs your data to leave
              your machine. Every revenue model pointed away from the thing that
              makes it worth using.
            </p>
            <p className="text-ink">
              So it is free and open. Read the capture layer. Check the schema.
              Build it yourself if you prefer your own binary.
            </p>
          </Reveal>
        </div>
      </Section>

      <Section className="py-10 pb-24">
        <Reveal>
          <h2 className="text-2xl font-semibold tracking-[-0.02em]">Where it stands</h2>
          <p className="mt-5 max-w-2xl text-[16px] leading-relaxed text-ink-muted">
            Version 1.0 is a finished, narrow product. It does the core thing
            properly rather than doing eight things adequately — document-level
            analytics, productivity reporting and finger-level analysis were all
            designed and then deliberately left out.
          </p>
          <p className="mt-4 max-w-2xl text-[16px] leading-relaxed text-ink-muted">
            Whether those arrive depends entirely on whether people want them.
            If you use KeySense and something is missing, the issue tracker is
            the roadmap.
          </p>
          <div className="mt-9 flex flex-wrap gap-3">
            <GhostButton href={REPO_URL}>
              <GitHubMark />
              Read the source
            </GhostButton>
            <GhostButton href={`${REPO_URL}/issues`}>Open an issue</GhostButton>
          </div>
        </Reveal>
      </Section>
    </>
  );
}
