<div align="center">

# KeySense

**Measures how you type. Never what you type.**

A keyboard analytics tool for Windows that counts keystrokes without recording text.
Runs offline. Stores counters, not content.

[Download for Windows](#install) · [How it works](#how-it-works) · [The privacy model](#the-privacy-model) · [Limits](#what-keysense-cannot-do)

</div>

---

## The problem

Typing is the highest-frequency thing most people do with a computer, and almost nobody has any data about it.

You don't know how much you actually typed today. You don't know how much of your "writing time" was writing versus staring. You don't know how heavily you lean on Backspace, whether your correction rate is climbing, or which application quietly consumed your afternoon.

Typing tests don't answer this. They measure a controlled two-minute performance under artificial conditions — a number that has almost nothing to do with how you type during real work.

The tools that *could* answer it have a different problem: to measure typing, the obvious approach is to record what was typed. That makes the tool a keylogger. Nobody sane installs a keylogger to satisfy their curiosity about their own Backspace habit, and they shouldn't.

So the space is empty. The measurement is easy; doing it in a way a reasonable person would accept is the hard part.

**KeySense exists to close that gap: give you real numbers about your typing, in a form that cannot expose what you wrote.**

---

## The solution

KeySense observes keyboard activity system-wide and immediately reduces it to counters.

It records that `KeyE` was pressed 288,431 times. It has no idea what words those E's were part of, what order they came in, or which document they landed in. There is no stage of the pipeline where text exists, and no table in the database that could hold a sentence.

That constraint shapes everything else in the product. It's not a policy applied on top of a keylogger — it's the architecture.

### What you get

| | |
|---|---|
| **Keyboard heatmap** | Your whole keyboard, coloured by how hard each key works. Lifetime, or any range. |
| **Typing sessions** | Automatically detected. Start typing, a session begins; stop for two minutes, it ends. |
| **Active typing time** | The time you were genuinely typing, not the time the document was open. |
| **Estimated WPM** | Derived from real work, and labelled as an estimate because that's what it is. |
| **Correction ratio** | How much you revise. Explicitly *not* called "accuracy". |
| **Per-application breakdown** | Which programs consume your keyboard. By executable — not by document. |
| **Shortcut counts** | How many times you actually pressed Ctrl+C this month. |
| **Share card** | A composed image of your stats, if you want to show someone. |

Everything works offline. There is no account, no sync, no telemetry, and no network code in the application at all.

---

## The privacy model

This is the part that matters, so it's stated precisely rather than reassuringly.

### What is stored

- How many times each key was pressed, by physical position on the keyboard
- Modifier shortcut counts, as counters (`Ctrl+KeyC → 4,812`)
- Session start times, durations, and active typing time
- The executable path of the application in the foreground
- Aggregate timing per session and per day

### What is never stored

- **Anything you typed.** No characters, words, sentences, passwords, or code.
- **The order keys were pressed in.** Counters are order-free. Sequence is what makes text reconstructable, so sequence is never persisted.
- **Individual keystroke timings.** Inter-key intervals are biometric — they can identify a person. They exist in memory only, long enough to compute aggregate active-time, and are discarded within seconds.
- **Window titles or document names.** Never read. This is where the private information in most "productivity trackers" actually lives — the document you're editing, the person you're chatting with, the URL you're on. KeySense doesn't look.
- **Clipboard contents.** Never accessed.
- **Screenshots.** Never taken.

### Why you can check this rather than trust it

The database is a plain SQLite file in your own AppData folder. Open it with any SQLite browser.

You'll find integer counters and a schema with nowhere to put a sentence. That's the whole verification — it takes about thirty seconds and requires trusting nobody.

This is also why the database **isn't encrypted**, which surprises people. Encryption would replace a schema you can inspect with a blob you have to take on faith. For a tool whose central claim is unverifiable by nature, being readable is the stronger position. The contents are key counts and application names — nothing about *what* was written.

That calculus would change the moment window titles were stored. They aren't, and that's not an accident.

### Three tracking modes

- **Standard** — counters, sessions, and which application was in front.
- **Private** — counters and sessions only. No application is written to disk at all.
- **Paused** — nothing is collected.

Switchable at any time from the tray, without restarting.

---

## What KeySense cannot do

Stating the limits plainly, because a tool that only advertises its strengths shouldn't be trusted with your keyboard.

**It cannot see input to elevated applications.** KeySense runs without administrator privilege by design. Windows therefore doesn't deliver it keystrokes typed into apps running as administrator, into UAC prompts, or into the sign-in screen. Those presses are missing from your statistics — not hidden, genuinely absent.

**Excluding an application is not complete protection.** You can exclude apps so nothing is recorded while they're in front, and there are presets for password managers. But passwords are also typed into browsers, RDP prompts, and installers. Exclusions reduce exposure; they don't eliminate it.

**The database is not encrypted.** Anything running under your Windows account can read it, exactly as KeySense does. See above for why that's a deliberate trade rather than an oversight.

**Estimates are estimates.** WPM derived from everyday typing is not comparable to a typing test, and is hidden entirely below 30 seconds of activity because short samples produce nonsense. Correction ratio measures how much you revise, not how many mistakes you made — Backspace doesn't prove an error.

**Windows only.** There is no macOS or Linux build.

---

## How it works

A short tour of the decisions that matter, for anyone evaluating whether the numbers mean anything.

### Holding a key counts once

Windows delivers a held key as a stream of repeat events, roughly thirty per second. Counting those would mean holding Backspace for two seconds registers sixty corrections — which then flows into your correction ratio, your WPM, and the heatmap.

KeySense collapses repeats: one physical press, one count. Hold duration is kept separately, so nothing is lost. This is the difference between numbers that are plausible and numbers that are correct.

### Active typing time is defined, not vibes

"Active typing time" means: gaps between keystrokes of five seconds or less count as typing; anything longer is idle. It is always less than session length, and both are shown.

Every metric in the app has a definition like this, available in the interface next to the number. If a number can't be explained in one sentence, it doesn't ship.

### Sessions end when you actually stop

A session ends after two minutes of inactivity — timed from your last keystroke, not from when the timeout expired, so sessions aren't silently inflated by the idle period. They also end when your PC locks, sleeps, or shuts down, which is what stops an overnight sleep from appearing as a nine-hour typing marathon.

### Sessions span applications

Switching from your editor to a browser and back doesn't create three sessions. It's one session, internally divided into segments, so per-application numbers stay accurate without fragmenting your history.

### It stays out of the way

KeySense runs in the system tray. Closing the window hides it; capture continues. It uses a negligible amount of CPU, and the database grows by a few megabytes a year because it stores counters rather than events.

---

## Install

Download the installer and run it.

**[Download KeySense for Windows](https://github.com/YOUR_USERNAME/keysense/releases/latest)**

- Windows 10 (1809 or later) or Windows 11, 64-bit
- Installs per-user — no administrator prompt
- No runtime prerequisites; everything needed is bundled

The installer is currently unsigned, so Windows SmartScreen will warn on first run. Choose **More info → Run anyway**. Checksums are published with each release if you want to verify what you downloaded.

### First run

KeySense collects nothing until you explicitly enable tracking on the final step of a five-step introduction. That step explains what's stored, what isn't, and what the tool cannot protect, before asking.

### Uninstall

Standard Windows uninstall. It asks whether to delete your statistics, and keeps them if you say no, so a reinstall picks up where you left off.

---

## Your data, in your control

- **Export everything** as JSON, from the Privacy screen. Data portability, not a feature.
- **Delete today**, delete a date range, delete per application, or delete everything. Full deletion is verified rather than assumed, and reports what it actually removed.
- **The database lives at** `%APPDATA%\KeySense\KeySense\keysense.db` — yours to inspect, back up, or delete by hand.

---

## Diagnostics

If something misbehaves, the app keeps two local logs alongside the database. They contain no key data, no counts, and no application paths — they're safe to paste into an issue, which is the point.

The Diagnostics screen reports the health of each subsystem, event counters, and known blind spots.

---

## Status

KeySense is a finished MVP being released to find out whether anyone else wants it.

The scope is deliberately narrow: it does the core thing well rather than doing eight things adequately. Document-level analytics, productivity reporting, exports beyond JSON, and finger-level analysis were all specified and then deliberately left out of this release.

If there's real interest, that's the roadmap. If there isn't, it remains a good tool that does one thing.

---

## Contributing

Issues and pull requests are welcome. Two things worth knowing before you start:

**The privacy boundary is enforced mechanically, not by convention.** The build fails if certain calls appear in the codebase. Any change that would let text, window titles, or key sequences reach storage is out of scope regardless of how it's implemented.

**Metrics need definitions.** A new number needs a one-sentence explanation that can sit next to it in the interface. If it can't be explained, it isn't ready.

---

## Licence

MIT. See [LICENSE](LICENSE).
