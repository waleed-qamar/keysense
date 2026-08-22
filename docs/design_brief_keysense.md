# KeySense — UI/UX Design Brief

**Version:** 1.0
**For:** Design production (self-contained — no other document required)
**Platform:** Windows 10/11 desktop application, Flutter
**Deliverable:** High-fidelity screen designs, dark and light, plus a component library

---

## 1. What KeySense Is

A Windows desktop app that measures **how you type** — not what you type.

It runs quietly in the background, counts keystrokes, groups activity into typing sessions, notes which application you were in, and presents it all as personal analytics. Think of it as a fitness tracker for your keyboard: *82,421 keys today, 2h 14m of active typing, 71 estimated WPM, 3.8% correction ratio.*

It never records text. No sentences, no passwords, no clipboard, no screenshots, no window titles, no file names. It stores counters — `KeyA: 128,731` — and nothing from which words could be reconstructed. **This is not a disclaimer to bury in settings; it is the product's main claim and the design's main job.**

### The one-line summary for every design decision

> A stranger installs this because a screenshot looked interesting, then has to decide within sixty seconds whether to trust it with their keyboard.

Every screen serves one of those two moments: *make it look interesting* or *make it feel trustworthy*.

---

## 2. Audience and Tone

**Who uses it:** self-quantifiers who already track their steps and screen time, and programmers who are curious about their own tool usage and skeptical by default. Technically literate. Allergic to marketing language. They will read the Privacy screen carefully and judge the whole product by it.

**Tone:** precise, calm, factual. An instrument, not a coach.

| Do | Don't |
|---|---|
| "Est. WPM 71" | "You're crushing it! 🔥" |
| "Correction ratio 3.8%" | "Accuracy 96.2%" |
| "Tracking is paused" | "Oops! We've lost you!" |
| "Active typing time 2h 14m" | "Productivity score: 87" |

No gamification. No streaks or badges. No emoji in the product UI. No exclamation marks. Never judge the user's numbers — report them.

**Honesty in labels is a hard requirement.** Estimated values say "Est." Approximations say "approx." The product never claims precision it does not have, because the audience will catch it and the entire trust proposition collapses with it.

---

## 3. Design Principles

1. **Density with air.** This is an analytics tool for people who like numbers. Show real density — but with generous line height and clear grouping, never a cramped grid.
2. **Tracking state is never ambiguous.** At every moment, on every screen, the user can tell whether KeySense is recording. This is a safety property, not decoration.
3. **Every number is explainable.** Any non-obvious metric carries a tooltip with a one-sentence definition. Written definitions are supplied in §9 — use them verbatim.
4. **The keyboard is the hero.** The heatmap is the product's signature image and the thing people screenshot. It gets the most design attention.
5. **Restraint.** Windows/Fluent-informed, modern, quiet. No glassmorphism, no bright gradients behind data, no decorative animation, no drop shadows competing with content.
6. **Dark first.** Design dark, then adapt light. Both ship and both must be finished.

---

## 4. Visual Language

### 4.1 Color — dark theme (primary)

| Token | Hex | Use |
|---|---|---|
| `bg.canvas` | `#0F1115` | App background |
| `bg.surface` | `#171A21` | Cards, panels |
| `bg.raised` | `#1E222B` | Hover, nested surfaces, table header |
| `bg.inset` | `#0B0D11` | Wells, code, chart plot areas |
| `border.subtle` | `#232833` | Card borders, dividers |
| `border.strong` | `#323947` | Input borders, focus track |
| `text.primary` | `#E6E9EF` | Headings, values |
| `text.secondary` | `#9AA3B2` | Labels, supporting copy |
| `text.tertiary` | `#68717F` | Axis ticks, timestamps, hints |
| `accent` | `#7C8CF8` | Primary actions, active nav, key focus |
| `accent.muted` | `#2A3054` | Accent fills at low emphasis |
| `success` | `#4ADE80` | Tracking active, healthy diagnostics |
| `warning` | `#FBBF24` | Paused, degraded |
| `danger` | `#F87171` | Error state, destructive actions |

### 4.2 Color — light theme

| Token | Hex |
|---|---|
| `bg.canvas` | `#F6F7F9` |
| `bg.surface` | `#FFFFFF` |
| `bg.raised` | `#F1F3F6` |
| `bg.inset` | `#FAFBFC` |
| `border.subtle` | `#E4E7EC` |
| `border.strong` | `#CBD1DA` |
| `text.primary` | `#12151B` |
| `text.secondary` | `#5A6373` |
| `text.tertiary` | `#8A93A3` |
| `accent` | `#4F5FD6` |
| `success` | `#15A05A` |
| `warning` | `#B45309` |
| `danger` | `#DC2626` |

### 4.3 Heatmap ramp

Seven stops, **monotonically increasing in lightness** so the ramp survives greyscale and colorblind viewing:

| Stop | Dark | Light | Meaning |
|---|---|---|---|
| 0 | `#181B22` | `#EDEFF3` | No presses |
| 1 | `#23294A` | `#D6DCF5` | Lowest decile |
| 2 | `#2E4180` | `#B0BDF0` | |
| 3 | `#3F5CBE` | `#8496E8` | |
| 4 | `#6C7FF0` | `#6C7FF0` | |
| 5 | `#A78BFA` | `#9B78F0` | |
| 6 | `#F2A65A` | `#E08A32` | Highest decile |

**Required:** a discrete legend with labeled buckets, not a bare gradient bar. Color is never the only encoding — every key also shows its count on hover, and the table view (§7.4) presents the same data without color at all.

### 4.4 Typography

**Inter** bundled, with Segoe UI Variable as fallback. All numeric values use **tabular figures** — counters must not jitter as digits change.

| Role | Size / line height | Weight |
|---|---|---|
| Display (hero counters) | 34 / 40 | 600 |
| Title | 22 / 28 | 600 |
| Section heading | 16 / 22 | 600 |
| Body | 14 / 20 | 400 |
| Label (stat captions, table headers) | 12 / 16 | 500, `text.secondary` |
| Caption | 11 / 14 | 400, `text.tertiary` |
| Key cap | 12 / 12 | 500 |

Uppercase only for small labels, with `0.04em` tracking. Never for headings.

### 4.5 Space, shape, elevation, motion

**Space:** 4 px base; use 4 / 8 / 12 / 16 / 24 / 32 / 48. Card padding 20. Grid gutter 16.

**Radius:** 6 controls · 10 cards · 14 modals and large panels · 6 key caps.

**Elevation:** dark theme uses a 1 px `border.subtle` plus a barely-there shadow — borders carry the hierarchy. Light theme uses `0 1px 2px rgba(16,24,40,.05)` for cards and `0 12px 32px rgba(16,24,40,.14)` for modals. Maximum two elevation levels on any screen.

**Motion:** 120 ms for hover/press, 180 ms for panel and route transitions, standard ease-out. Charts animate once on load, never on data refresh. Live counters increment in place with no animation — a number that flies in is a number that is hard to read.

---

## 5. Layout

Minimum window 1280 × 800; design at 1440 × 900. Content area caps at 1440 and centers beyond that.

```text
┌──────────────────────────────────────────────────────────────────────┐
│  ⌨ KeySense                                    ● Tracking     ⚙  ─ □ ✕│  56 px title bar
├──────────────┬───────────────────────────────────────────────────────┤
│              │                                                       │
│  Dashboard   │   Screen content                                      │
│  Live        │   ─────────────────                                   │
│  Keyboard    │   24 px padding, 16 px gutters, 12-col grid           │
│  Sessions    │                                                       │
│  Applications│                                                       │
│              │                                                       │
│  ───────     │                                                       │
│  Settings    │                                                       │
│  Privacy     │                                                       │
│  Diagnostics │                                                       │
└──────────────┴───────────────────────────────────────────────────────┘
   240 px nav
```

Nav rail collapses to 64 px (icons only) below 1100 px width. The **tracking status pill sits in the title bar** and is therefore visible on every screen, in every state — this is principle 3 made structural.

---

## 6. Component Library

Design each with default / hover / active / focus / disabled states, in both themes.

**Tracking status pill** — the most important component. Four states, each distinguishable without relying on color: `● Tracking` (success, filled dot), `❙❙ Paused` (warning, pause glyph), `▲ Error` (danger, triangle), `◌ Private mode` (accent outline, hollow dot). Clicking opens a menu with pause/resume and mode switching.

**Stat tile** — label (12 uppercase, secondary), value (display, tabular), optional delta versus prior period, optional `?` affordance revealing the §9 definition. Height fixed so rows align.

**Card** — surface, 1 px border, radius 10, 20 padding. Optional header with title and a right-aligned control.

**Key cap** — rounded rect, centered label, heatmap fill, subtle border. Modifier and space keys are wider per layout data. Hover reveals a tooltip with key name and count.

**Keyboard heatmap** — full ANSI 104-key layout, faithful proportions and gaps. Discrete legend below. Range selector above.

**Data table** — 40 px rows, 36 px header at `bg.raised`, right-aligned numerics with tabular figures, zebra-free (use dividers), sortable headers, whole-row hover.

**Range selector** — segmented control: Today · 7 days · 30 days · All time.

**Application row** — 20 px icon, name, executable path in caption grey, metric, share bar.

**Sparkline / area chart** — single accent series, no gridline clutter, axis labels in `text.tertiary`, hover crosshair with value tooltip.

**Empty state** — centered, 320 px max width, quiet icon, one-line explanation, one action.

**Toggle, select, text input, modal, toast, tooltip** — standard, Fluent-informed, nothing exotic.

---

## 7. Screens

Twelve surfaces. Design all in dark; adapt all to light.

### 7.1 Onboarding — *the trust moment*

Five steps, full-window, no nav rail. Tracking is **off** until the user finishes.

1. **Welcome** — wordmark, one line: *"KeySense measures how you type — never what you type."* Continue.
2. **What it measures** — three or four illustrated points: keys pressed, typing sessions, application breakdown, keyboard heatmap.
3. **Privacy** — the critical screen. Two side-by-side columns: **Stored** (key counts, session times, application names) and **Never stored** (typed text, passwords, clipboard, screenshots, window titles, document and file names). Plain, factual, no reassuring adjectives. A footnote states the honest limits: *"KeySense cannot see input to apps running as administrator. Excluding an app reduces exposure but is not complete protection."* Including this **increases** trust with this audience — the design must not hide it.
4. **Start with Windows** — a single opt-in toggle, defaulted **off**.
5. **Enable tracking** — one primary button. Copy makes clear that nothing has been collected yet and nothing will be until this is pressed.

Progress indicator across all five. Back is always available. Nothing is prechecked.

### 7.2 Dashboard — *the screenshot*

The screen people will post. It must be dense, legible, and immediately impressive.

- **Header** — greeting-free. Title "Today" with the range selector on the right.
- **Stat row** (6 tiles): Keys Today · Estimated Words · Active Typing Time · Est. WPM · Sessions · Correction Ratio. Each with a delta versus the previous equivalent period.
- **Typing activity** (8 cols) — area chart across the selected range, hourly buckets for Today.
- **Top keys** (4 cols) — horizontal bars, top 8 keys with counts.
- **Keyboard heatmap** (7 cols) — compact preview, links to the full Keyboard screen.
- **Top applications** (5 cols) — top 5 with share bars and percentages.
- **Top shortcuts** (4 cols) — `Ctrl+C 4,812`, `Ctrl+V 3,901`, `Ctrl+S 2,204`, `Alt+Tab 1,876`, `Ctrl+Z 1,455`.
- **Recent sessions** (8 cols) — five rows: time, application, duration, keys, est. WPM.

### 7.3 Live Session

Near-real-time. Large session timer at top. Below: keys this session, est. WPM, correction ratio, current application. A rolling activity strip showing the last few minutes. Updates once per second with no animated transitions.

**Idle state** (tracking on, nothing typed recently): *"No active session. Start typing and KeySense will begin one."*

### 7.4 Keyboard

The full-page heatmap. Range selector plus an application filter. Full ANSI layout at generous scale, discrete legend, and a summary strip (most-pressed key, keys covered, left/right hand split).

**A "Table" toggle is required** — the same data as a sortable list of key / count / share, fully usable with no color. This is an accessibility requirement, not an optional view, and it must be designed with the same care as the heatmap.

### 7.5 Sessions and Session Detail

**List:** range selector; table with date, start time, duration, active time, application, keys, est. words, est. WPM, corrections. Sortable. Row click opens detail.

**Detail:** header with date, time span, duration. Stat row. A per-application breakdown (a session may span several — show them as a horizontal timeline of segments). Top keys for the session. A mini heatmap.

### 7.6 Applications and Application Detail

**List:** application icon, display name, executable path in caption, total keys, active time, sessions, est. words, correction ratio, share bar. Sortable. Includes an **Excluded** section listing excluded apps with a restore action.

**Detail:** stat row for the app, activity chart over time, its own heatmap, its session list, and an "Exclude this application" action that warns it will stop all collection for the app and offers to delete existing history.

### 7.7 Settings

Grouped sections: **Tracking** (mode — Standard / Private / Paused, with each explained in one line; idle timeout slider, 30 s–30 min, default 2 min) · **Startup** (start with Windows; start minimised to tray) · **Excluded applications** (list with add/remove, plus optional presets — password managers, banking, messaging — each carrying the caveat that presets are not complete protection) · **Appearance** (theme: system / dark / light) · **About** (version, licence, checksum).

### 7.8 Privacy — *a system readout, not a policy page*

Must read as live status, not marketing. A two-column table of what is and is not collected, showing **current actual state** — with real values where applicable (database location, size, encryption status, network status "no network code present").

Below: **Export all data (JSON)** — data portability, presented as a right rather than a feature. Then **Delete data**, with options for today, a date range, per application, or everything. Destructive actions use `danger`, require typed confirmation for "delete everything," and report what was actually removed afterwards.

The honest limits from onboarding step 3 are repeated here in full.

### 7.9 Diagnostics

A status list: Keyboard hook · Foreground tracking · Database · Tray · Autostart — each Healthy / Degraded / Error with a timestamp. Counters: events received, events dropped, database writes, database errors, hook re-arms, queue depth, database size, last successful write. A Retry action when anything is unhealthy, and a "Copy diagnostics" button producing text safe to paste publicly (no key data, no application paths).

### 7.10 Share card

A composed export, not a screenshot. Roughly 1200 × 675 (16:9, sized for social). Contains the heatmap, three or four headline numbers, a period label, and a small wordmark. Must look deliberate at thumbnail size in a social feed. Design dark and light variants.

### 7.11 Global states

- **No data yet:** *"No keyboard activity yet. Start typing and KeySense will build your keyboard profile."*
- **Paused:** a persistent banner across content screens — *"Tracking is paused. Resume to continue collecting statistics."* with a Resume action. Existing data stays visible but visually de-emphasised.
- **Hook error:** *"Keyboard monitoring is unavailable. KeySense could not start its Windows keyboard monitor."* with Retry and Open Diagnostics.
- **Loading:** skeleton blocks matching final layout. No spinners on data screens.

### 7.12 System tray

Icon states matching the tracking pill (tracking / paused / error) and readable at 16 px in both Windows themes. Menu: Open KeySense · tracking status line · Pause or Resume · Settings · Exit.

---

## 8. Accessibility — Required

- Full keyboard navigation with a logical tab order; every interactive element reachable.
- Visible focus ring: 2 px `accent`, 2 px offset. Never removed.
- WCAG AA contrast in both themes — 4.5:1 body, 3:1 large text and meaningful graphics. Verify `text.tertiary` on every surface it is used on.
- **No information conveyed by color alone.** The tracking pill carries a glyph. Chart series carry labels. The heatmap has its table view.
- Respect Windows display scaling to 200% without clipping or overlap.
- Respect the OS reduced-motion setting: disable all transitions when set.
- Every icon-only control has a text label available to screen readers.

---

## 9. Metric Definitions — Use Verbatim in Tooltips

Copy these exactly. They are the product's promise that every number is explainable.

| Metric | Tooltip text |
|---|---|
| **Keys** | Total key presses. Holding a key counts once, not once per repeat. |
| **Estimated words** | Character keys and spaces divided by five — the standard word-length convention. An estimate, not a word count. |
| **Active typing time** | Time spent actually typing. Gaps longer than five seconds are not counted, so this is always less than session length. |
| **Est. WPM** | Estimated words divided by active typing time. Measured from everyday typing, so it is not comparable to a typing test. Hidden below 30 seconds of activity. |
| **Correction ratio** | Backspace and Delete presses as a share of character keys. It shows how much you revise — it does not measure errors or accuracy. |
| **Sessions** | A session starts when you begin typing and ends after two minutes of inactivity, or when your PC locks or sleeps. |
| **Application share** | Share of key presses made while this application was in the foreground. |

**Wording rules:** always "Est. WPM," never "WPM." Always "correction ratio," never "accuracy." Always "estimated words," never "words typed."

---

## 10. Sample Data

Use these values throughout so the designs look like a real installation rather than a demo. They are internally consistent — check the arithmetic if you change them.

**Today:** 18,204 keys · 2,914 est. words · 1h 12m active typing · 68 est. WPM · 5 sessions · 4.1% correction ratio

**Lifetime:** 2,847,193 keys · 412 days tracked · top key `Space` at 461,208

**Top keys:** Space 461,208 · E 288,431 · T 204,119 · A 198,772 · O 176,203 · Backspace 142,884 · N 141,092 · I 138,556

**Top applications:** Visual Studio Code 38% · Google Chrome 24% · Microsoft Word 17% · Slack 11% · Windows Terminal 6% · Other 4%

**Recent sessions:** 14:22 VS Code, 42m, 6,104 keys, 71 WPM · 13:05 Chrome, 18m, 1,882 keys, 54 WPM · 11:40 Word, 1h 06m, 8,910 keys, 76 WPM

**Shortcuts:** Ctrl+C 4,812 · Ctrl+V 3,901 · Ctrl+S 2,204 · Alt+Tab 1,876 · Ctrl+Z 1,455

---

## 11. Do Not

- Do not use emoji, badges, streaks, celebration states, or motivational copy.
- Do not label anything "accuracy," "productivity score," or "efficiency."
- Do not use glassmorphism, neon glows, or gradient backgrounds behind data.
- Do not animate numbers.
- Do not use red or green to mean "good" or "bad" performance — the product does not judge. Reserve them for system states.
- Do not soften or hide the privacy limitations. Stating them plainly is what earns this audience's trust.
- Do not design a screen the code cannot fill: everything shown must derive from key counts, timings, session boundaries, and application names. There is no text, no window titles, no document or file names, and no key sequences anywhere in the data.
- **The application is the finest grain of attribution.** Never mock up a document, file, tab, or project name — no "Assignment10.docx," no "main.dart," no browser tab titles. The correct depth is "Microsoft Word — 42,871 keys." A design that shows anything more specific is showing data the product refuses to collect.

---

## 12. Deliverables

1. Component library — all of §6, every state, both themes.
2. Twelve screens in dark: onboarding (5 steps), dashboard, live session, keyboard (heatmap + table), sessions, session detail, applications, application detail, settings, privacy, diagnostics, share card.
3. Light adaptations of all of the above.
4. Global states: empty, paused, hook error, loading skeletons.
5. Tray icon set — three states, 16/20/24/32 px, light and dark Windows themes.
6. App icon and wordmark. **Must not** read as surveillance software: no eye motifs, no magnifying glass, no crosshair, no lock-and-key clichés. Suggested direction: a single stylised key cap or a keyboard row abstracted into a bar chart.
7. Color and type token export as JSON or CSS custom properties for direct implementation.
