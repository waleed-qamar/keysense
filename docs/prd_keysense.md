# KeySense — Product Requirements Document

**Version:** 2.0
**Supersedes:** `prd_keysense.md` v1.0
**Status:** Approved baseline for MVP build
**Target platform:** Windows 10 / 11, x64
**Strategy:** Ship a narrow, trustworthy MVP → validate demand publicly → expand only on evidence

---

## 1. Executive Summary

KeySense is a Windows desktop application that turns keyboard activity into local, privacy-conscious analytics. It answers questions like *how much did I type today*, *which keys do I lean on*, *how much do I correct myself*, *how long are my typing sessions*, and *which applications consume my keyboard*.

KeySense observes keyboard activity in the background, aggregates it locally, groups it into sessions, attributes it to the foreground application, and presents results in a desktop dashboard.

It is explicitly **not a keylogger**. The architecture stores derived counters, never text. Typed content, clipboard, screen contents, and key-by-key transcripts are out of scope — not as a policy that could be relaxed later, but as a property of the data model.

> **Central principle: observe keyboard behavior, not the user's private writing.**

### 1.1 What changed from v1.0

Eleven substantive changes, each of which either fixes a correctness bug in the spec or reduces MVP risk:

| # | Change | Reason |
|---|---|---|
| 1 | **Window titles are never collected; attribution is per-application only** | Removes the largest privacy exposure and unbounded table growth; per-app totals are the intended granularity |
| 2 | **Key repeats are collapsed, not counted** | Counting held-key repeats corrupts WPM, correction ratio, and the heatmap |
| 3 | **Key-up events are now captured** | Required to detect repeats and hold duration |
| 4 | **"Active typing time" is precisely defined** | It is the denominator of the headline metric and was undefined |
| 5 | **Session data model gains segments** | v1 schema could not express "one session spanning multiple apps" |
| 6 | **Hook runs on a dedicated native thread** | Flutter UI jank would otherwise cause Windows to silently uninstall the hook |
| 7 | **Database encrypted at rest** | The privacy pitch must be a property, not a promise |
| 8 | **Lifecycle events close sessions** | Lock / sleep / shutdown otherwise produce 9-hour "sessions" |
| 9 | **Antivirus & code signing added to risk model** | This binary looks exactly like malware to heuristic scanners |
| 10 | **MVP cut to 9 screens** | Documents screen removed entirely; Productivity, Reports, finger analytics deferred |
| 11 | **Share card added** | The validation strategy needs a shareable artifact |

---

## 2. Strategy and Release Plan

KeySense is built in two phases separated by a **public demand test**.

### Phase 1 — MVP (this document's build scope)

Deliver a complete, polished, trustworthy product with a narrow feature set. Publish it, post about it on social channels, and measure real reaction.

The MVP must be **small in scope but finished in quality**. A half-built product with ten features validates nothing; a complete product with five features validates the premise.

### Validation gate

After public release, evaluate against §14 success criteria. If signal is strong, proceed to Phase 2. If it is weak, the sunk cost is one narrow app rather than a 14-screen platform.

### Phase 2 — Conditional expansion

Productivity reporting, exports, finger analytics, insight engine, and international layouts. Scoped in §13; deliberately not designed in detail until the gate is passed. Note that document-level analytics is **not** on this list — see NG8.

---

## 3. Problem Statement

Keyboard activity is among the most frequent forms of human–computer interaction, and users have essentially no visibility into it.

A student writing an assignment does not know how many corrections they made, how long they actually spent typing versus sitting still, or how their session today compares to last week. A programmer does not know how heavily they lean on Backspace, Tab, or brackets. Typing tests produce a controlled score under artificial conditions; they say nothing about how a person types during real work.

KeySense fills that gap with passive, local, continuous measurement.

---

## 4. Goals and Non-Goals

### 4.1 Goals

- **G1 — Reliable global measurement.** Capture keyboard activity across the desktop via a system-level hook that never interferes with typing.
- **G2 — Lifetime and daily statistics.** Maintain per-key and per-category counts over time.
- **G3 — Automatic sessionization.** Convert continuous activity into meaningful sessions with no user action.
- **G4 — Application attribution.** Associate activity with the foreground application.
- **G5 — Interpretable analytics.** Every number has a written definition, visible in the UI.
- **G6 — Privacy as an architectural property.** The product cannot reveal what was typed, because it never has that data.
- **G7 — Low system impact.** Continuous operation at negligible CPU, memory, and disk cost.
- **G8 — Fully offline.** No network required for any feature.

### 4.2 Non-Goals

- **NG1** — No text capture. No sentences, documents, passwords, chats, emails, or code.
- **NG2** — No clipboard monitoring.
- **NG3** — No screen capture.
- **NG4** — No keystroke injection. KeySense never simulates or modifies input. *(Test harnesses are exempt and ship only in test builds — see §11.4.)*
- **NG5** — Not employee surveillance. No hidden mode, no remote reporting, no multi-user administration.
- **NG6** — No cloud dependency.
- **NG7** — Windows only. macOS and Linux are not V1 concerns.
- **NG8 (new)** — **No window titles and no document-level analytics — permanently, not just in MVP.** Keyboard activity is attributed to an *application* and nothing finer. "Microsoft Word — 42,871 keys" is the intended granularity; which document was open is neither recorded nor recoverable. See §7.3.

---

## 5. Target Users

The MVP is aimed at two personas. The other two are Phase 2 audiences and are listed for context only.

**Persona A — The self-quantifier (primary).** Already tracks something about themselves — steps, sleep, screen time, code commits. Wants keyboard usage as another measurable dimension. Values lifetime counters, trends, and the heatmap. This person is also the most likely to *share* a screenshot, which makes them the validation audience.

**Persona B — The programmer (primary).** Curious about their own tool usage. Wants per-application breakdown, shortcut counts, and session lengths. Technically capable of evaluating the privacy claims, and skeptical by default — winning this person's trust is the hardest and most valuable outcome of the MVP.

*Phase 2:* Persona C — student/writer (served by per-application writing totals and session trends, not by document breakdowns). Persona D — typing learner (needs finger analytics and coaching).

---

## 6. Product Principles

- **P1 — Privacy by architecture.** Collect the minimum. Prefer designs where a privacy violation is impossible rather than merely prohibited.
- **P2 — Local first.** Full functionality with no network adapter present.
- **P3 — Aggregate, don't record.** Store counters, not events.
- **P4 — Every metric is defined.** If a number cannot be explained in one sentence in the UI, it does not ship.
- **P5 — Passive.** No timers to start or stop.
- **P6 — Honest about accuracy.** Estimates are labeled as estimates, everywhere, always.
- **P7 — No silent expansion.** Any future capability that widens data collection requires a fresh, explicit opt-in — never a default flipped by an update.

---

## 7. Data Collection Model

This section is normative. It defines exactly what KeySense knows.

### 7.1 What is collected

| Data | Granularity | Retained |
|---|---|---|
| Key identity (e.g. `KeyA`, `LeftShift`, `Backspace`) | Per normalized key | As counts only |
| Key press counts | Per key, per day, per session segment | Indefinitely until deleted |
| Modifier chords (e.g. `Ctrl+C`) | Per chord | As counts only |
| Session boundaries and durations | Per session | Per retention setting |
| Foreground application | Executable path + display name | Indefinitely until deleted |
| Aggregate timing (active typing seconds) | Per session / per day | Indefinitely until deleted |

### 7.2 What is never collected

Typed characters or text of any kind. Key *sequences* or ordering. Individual keystroke timestamps at rest. Clipboard. Screen contents. Window titles. Document names. Filenames. URLs. Network transmission of anything.

### 7.3 Sequence and timing are treated as sensitive

Two clarifications that v1.0 did not make, and that materially constrain the design:

**Key order is never persisted.** Aggregated counters are order-free. Bigram/transition analytics (a Phase 2 candidate) would make short strings partially reconstructable and must be treated as a new data category under P7, not as a reporting feature.

**Per-keystroke timing is biometric.** Keystroke dynamics can identify individuals. Precise inter-key intervals therefore live **in memory only**, are used to compute aggregate active-time and hold statistics, and are discarded within the flush window (≤ 5 s). Nothing finer than per-session aggregate timing is ever written to disk.

**Window titles are never collected, and the product has no document dimension.** Titles are where the private information actually lives — document names, chat participants, email subjects, URLs. Application attribution by executable path is the intended granularity, not a temporary simplification: KeySense reports *"Microsoft Word — 42,871 keys"* and has no way to say which file that was, because it never asked.

This is a permanent product boundary rather than a deferred feature, and the Privacy screen states it as such. It also means the app can honestly say that installing KeySense reveals nothing about what you were working on — only which tools you were working in.

### 7.4 Honest limits

The product must state these plainly in onboarding and on the Privacy screen. Overstating protection is worse than the gap itself.

- **Excluded applications are not comprehensive protection.** Passwords are typed into browsers, RDP prompts, installers, and UAC dialogs — not only into password managers. Presets reduce exposure; they do not eliminate it.
- **Elevated windows are invisible to KeySense.** A non-administrator process receives no input from elevated windows or the Windows secure desktop (UAC, Ctrl+Alt+Del, lock screen). This is by design (§10, SEC-006) and means counts under-report. Diagnostics must say so.
- **Encryption at rest protects against other users of the machine, not against software running as you.** Anything running under your own account can read what you can read. Stated, not glossed.

---

## 8. Metric Definitions

Normative. These definitions are also the source text for the UI's "what does this mean?" tooltips (P4).

### 8.1 Key classification

**Character-like keys** — letters, digits, punctuation and symbol keys, and **Space**.
**Correction keys** — Backspace and Delete.
**Excluded from character counts** — Enter, Tab, Escape, all modifiers, navigation keys, function keys, system/media keys, and anything not in the character-like set. These are still counted individually and appear in the heatmap and per-key statistics; they simply do not contribute to word estimation.

### 8.2 Key press

One key press = one physical depression of a key. Auto-repeat from holding a key **does not** produce additional presses (§9.2). Hold duration is recorded separately as an aggregate.

### 8.3 Estimated words

```
estimatedWords = characterLikePresses / 5
```
Standard gross-words convention: spaces count, corrections do not subtract. Always labeled "estimated."

### 8.4 Active typing time — *definitive*

For an ordered series of qualifying key presses within a session, with `ACTIVE_GAP_CEILING = 5000 ms` and `BURST_TAIL = 1000 ms`:

- A **burst** is a maximal run of consecutive presses where each gap ≤ `ACTIVE_GAP_CEILING`.
- `activeTypingMs = Σ(all gaps within bursts) + (BURST_TAIL × number of bursts)`
- Gaps larger than the ceiling contribute nothing.
- A single isolated press contributes exactly `BURST_TAIL`.

So a session with wall-clock duration 40 minutes and 12 minutes of active typing reports 12 minutes as "Active typing time," and the dashboard shows both numbers. This is the denominator for WPM and KPM.

### 8.5 Estimated WPM

```
estimatedWpm = estimatedWords / (activeTypingMs / 60000)
```
**Suppression rule:** if `activeTypingMs < 30000`, WPM is not shown — the UI displays `—`. Short denominators produce meaningless spikes.

WPM is displayed as "Est. WPM" and its tooltip must state that it is derived from passive activity and is not comparable to a typing test.

### 8.6 Correction ratio

```
correctionRatio = (backspaceCount + deleteCount) / max(characterLikePresses, 1)
```
The denominator excludes the correction keys themselves, so the ratio may exceed 100% in heavy-deletion sessions. That is intentional and correct.

Never labeled "accuracy." Permitted labels: *correction ratio*, *deletion rate*, *Backspace intensity*.

### 8.7 Consistency invariants

Enforced in tests (§11.1):

```
totalKeyPresses  == Σ(per-key counts)  for the same scope
totalKeyPresses  >= characterLikePresses
session totals   == Σ(its segment totals)
daily totals     == Σ(segments whose local date == that day)
activeTypingMs   <= wallClockMs
```

---

## 9. Functional Requirements — Capture

### 9.1 Hook

- **FR-CAP-001** — While tracking is enabled, the app SHALL capture global key-**down** and key-**up** events. *(Key-up is new in v2 and required by §9.2.)*
- **FR-CAP-002** — Keys SHALL be identified by stable normalized identity derived from virtual-key code plus scan code plus the extended-key flag. `LeftShift` and `RightShift`, `LeftCtrl`/`RightCtrl`, and numpad versus main-row keys MUST remain distinct.
- **FR-CAP-003** — The hook callback SHALL run on a dedicated native thread that performs no other work, and SHALL never be blocked by Flutter UI activity.
- **FR-CAP-004** — The hook callback SHALL do nothing but read the event struct, write a fixed-size record to a ring buffer, and chain to the next hook. It MUST NOT touch SQLite, the filesystem, the UI, analytics, or the network, and MUST NOT allocate.
- **FR-CAP-005** — Events SHALL be handed to the application through a bounded in-memory queue drained asynchronously.
- **FR-CAP-006** — Synthetic/injected events SHALL be identified via the hook's injected flag and excluded from statistics by default. A setting MAY allow inclusion; test builds MAY override.
- **FR-CAP-007** — Precise event timestamps SHALL exist only in memory and only until the aggregation flush that consumes them (≤ 5 s). They are never persisted.
- **FR-CAP-008 (new)** — The hook SHALL be monitored for liveness and re-armed on a schedule, with duplicate suppression across re-arm (see TDD §4.4). Hook state SHALL be visible in Diagnostics.

### 9.2 Auto-repeat — *resolved decision*

**Held keys produce exactly one press.**

Windows delivers auto-repeat as consecutive key-down events with no intervening key-up. KeySense maintains a per-key down-state map:

- key-down for a key already down → **repeat**, not a new press; increments that press's repeat counter
- key-up → clears the down-state
- a key held with no repeat activity for > 30 s → down-state cleared defensively (missed key-up)
- all down-state cleared on hook re-arm, session lock, and resume

**Rationale (this reverses v1.0 OQ1):** holding Backspace for two seconds yields ~60 key-down events. Counting those inflates the correction ratio, distorts the heatmap, deflates WPM, and makes arrow-key scrolling look like typing. Every headline metric would be wrong. Repeat *counts* and hold durations are retained as separate aggregates so nothing analytically interesting is lost.

### 9.3 Modifier chords

On each non-modifier key-down, the currently-held modifier set is snapshotted and, if non-empty, recorded as a chord counter (e.g. `Ctrl+Shift+KeyS`). Chord data is collected in the MVP; a dedicated shortcuts screen is Phase 2. The dashboard surfaces a small "Top shortcuts" card.

### 9.4 Application attribution

- **FR-APP-001** — The foreground application SHALL be tracked via a foreground-change system event, not by polling on every keystroke.
- **FR-APP-002** — Application identity is the **executable path**; process name and a friendly display name are secondary and display-only.
- **FR-APP-003** — Window titles SHALL NOT be read or stored. No Win32 call that retrieves window text may appear in the codebase (enforced by CI — see TDD §4.5).
- **FR-APP-004** — If the foreground application cannot be determined, activity is attributed to `Unknown` and still counted in global totals.

### 9.5 Exclusions

- **FR-EXC-001** — Users SHALL be able to exclude applications by executable path or process name.
- **FR-EXC-002** — While an excluded application is in the foreground, events are discarded entirely — not counted in per-app statistics, session statistics, or global totals.
- **FR-EXC-003** — Optional editable presets (password managers, banking, private messaging) MAY be offered, accompanied by the §7.4 caveat. They MUST NOT be described as complete.
- **FR-EXC-004** — When an application is newly excluded, the user SHALL be offered deletion of that application's existing history.

---

## 10. Sessionization and Lifecycle

### 10.1 Session rules

A session **opens** when tracking is enabled, a qualifying key press arrives, and no session is active.

A session **closes** when any of the following occurs — this list is normative and its absence in v1.0 was a defect:

| Trigger | Detail |
|---|---|
| Idle timeout | `now − lastQualifyingPress ≥ idleTimeout`. Default **120 s**, configurable 30 s – 30 min |
| Workstation lock | Session-change notification |
| System suspend / hibernate | Power broadcast, flushed before sleep |
| System shutdown / logoff | Flush and close |
| User pauses tracking | Immediate close |
| Application exit | Flush and close |

On resume from sleep or unlock, the next key press opens a new session. Durations are computed from a **monotonic clock**, never wall-clock, so NTP corrections and DST shifts cannot produce negative or inflated durations.

### 10.2 Sessions span applications

Switching applications does **not** end a session. Instead the session is internally divided into **segments**, one per contiguous run of activity in a single application. `Word → Browser → Word` is one session with three segments.

This resolves v1.0's contradiction between §14 and its schema: segments are a first-class stored entity, and all per-application analytics are computed from them.

### 10.3 Day boundaries

A session that crosses local midnight is **not** split. It appears in session history under its start date. Daily aggregates are attributed per-press using the local date at press time, so both views stay correct.

`date_key` is assigned at write time from the machine's local timezone and is **never** retroactively recomputed. Travelling across timezones does not rewrite history.

### 10.4 Single instance

Only one KeySense process may run per user session, enforced by a named mutex. A second launch surfaces the existing window and exits. Two instances would double-count everything.

---

## 11. Quality Requirements

### 11.1 Unit tests (required)

Key normalization; key classification; **repeat collapsing**; chord detection; sessionization including every §10.1 close trigger; active-time computation; WPM including the suppression rule; correction ratio; aggregation rollups; all §8.7 invariants.

### 11.2 Integration tests (required)

Database migrations forward from every shipped schema version; crash recovery (kill mid-flush, verify consistency); encryption key provisioning and rotation; startup registration; exclusion enforcement; data deletion completeness.

### 11.3 Windows integration tests (required)

Hook install/uninstall/re-arm; duplicate suppression across re-arm; foreground change detection; modifier and left/right key distinction; lock/sleep/resume session closure; tray behavior; single-instance enforcement.

### 11.4 Test harness exemption

Automated capture testing requires synthetic input via `SendInput`, which NG4 forbids in the product and FR-CAP-006 filters out by default. **Carve-out:** the injection harness lives in `test/` and never ships in release builds, and the injected-event filter is overridable under test only. This must be verified by a release-build check.

### 11.5 Service level objectives

Measurable targets replacing v1.0's qualitative criteria:

| Metric | Target |
|---|---|
| Hook uptime | ≥ 99.9% of tracking-enabled time |
| Events dropped (queue overflow) | < 0.01% |
| Added input latency | Unmeasurable in blind typing test; ring-buffer write < 5 µs |
| CPU, idle | < 0.5% average |
| CPU, sustained typing | < 2% average |
| Memory working set | < 150 MB |
| Dashboard query p95 | < 100 ms at 2 years of simulated data |
| Database growth | < 15 MB / year at heavy use |
| Crash-free sessions | ≥ 99.5% |

### 11.6 Soak requirement

Before any code is built on top of the capture layer, the Milestone 1 spike must survive a **72-hour continuous soak** with zero silent unhooks, zero crashes, verified counts against a known input sequence, and no perceptible typing latency.

---

## 12. MVP Scope

### 12.1 Screens (9 + 2 detail views)

1. **Onboarding** — what it does, what it stores, what it never stores, how to pause, how to delete. Tracking is **off** until the user explicitly enables it on the final step.
2. **Dashboard** — headline counters, activity chart, top keys, top applications, top shortcuts, recent sessions, prominent tracking state.
3. **Live Session** — near-real-time session timer, keys, est. WPM, correction ratio, current application.
4. **Keyboard** — the heatmap. Range selector, legend, and a required alternative table view.
5. **Sessions** — history list, preset date ranges, session detail view.
6. **Applications** — per-app statistics list, application detail view.
7. **Settings** — tracking mode, idle timeout, exclusions, autostart, theme.
8. **Privacy** — live statement of what is and is not collected, export-all, and full deletion.
9. **Diagnostics** — subsystem health, counters, and the §7.4 honest-limits disclosures.

### 12.2 Capabilities

Global hook with repeat collapsing · sessionization with full lifecycle handling · application attribution · encrypted local SQLite with migrations · system tray with pause/resume · autostart via per-user `Run` key · application exclusions · Standard / Private / Paused tracking modes · complete data deletion · **JSON export-all** (data portability, on the Privacy screen — not a reports feature) · **share card** (§12.3) · signed installer.

### 12.3 Share card — validation instrument

A one-click export rendering the user's stats as a PNG designed for social posting: heatmap, headline counters, and a small wordmark. Never generated or uploaded automatically; the user chooses to create and share it.

This exists because the release strategy depends on people showing the product to other people, and a screenshot of a dashboard is a worse artifact than something composed for the purpose.

### 12.4 Tracking modes

| Mode | Global key counts | App attribution | Sessions |
|---|---|---|---|
| **Standard** | yes | yes | yes |
| **Private** | yes | no | yes |
| **Paused** | no | no | no |

Mode changes take effect immediately with no restart. Pause state persists across restarts.

---

## 13. Explicitly Out of MVP

Deferred to Phase 2, conditional on the validation gate. Listed so nobody rebuilds them by accident.

Productivity screen and any composite "productivity score" · Reports screen, CSV export, PDF · Finger and hand analytics · Insight engine · Advanced/combinable filters and global search · Key transition (bigram) analytics — *and note §7.3: this is a new data category, not a feature toggle* · Typing goals and notifications beyond error alerts · Configurable retention policies · Non-US keyboard layouts · Cloud sync, AI summaries, mechanical keyboard integration.

**Not on this list, and not deferred:** window titles and document analytics are out of the product permanently (NG8), not queued for Phase 2.

**Architectural obligation:** the MVP must not make the deferred items expensive later. Specifically, the keyboard layout must be data-driven rather than a hard-coded widget tree, so QWERTZ/AZERTY/Colemak become configuration rather than a rewrite.

---

## 14. Success Criteria

### 14.1 MVP is done when

Global capture is reliable and passes the §11.6 soak · repeats collapse correctly · all §8 metrics match their definitions in tests · sessions open and close on every §10.1 trigger · application attribution works · all 9 screens function · heatmap and its table view work · tray, pause/resume, autostart work · complete deletion verifiably empties the database · migrations run forward cleanly · the app functions with no network adapter · onboarding precedes any collection · a **signed** installer builds and passes a clean Defender scan · all §11.5 SLOs are met.

### 14.2 Validation gate

The premise is validated if a user can install it, enable tracking, forget about it, return days later, immediately understand their statistics, and *want to show someone*.

Signals to measure after public posting: installs, day-7 retention (did tracking stay on?), share cards generated, unprompted feature requests, and — most importantly — whether the privacy model is *believed*. Skepticism about the privacy claims, if it dominates the response, is itself a finding: it means the answer is source availability (§15.2), not more features.

---

## 15. Risks

### 15.1 Antivirus, SmartScreen, and reputation — *highest delivery risk*

A global keyboard hook plus autostart plus a local database of keystroke counts is the textbook heuristic signature of a keylogger. Expect Defender and third-party flags, and SmartScreen warnings on any low-reputation binary. This risk was entirely absent from v1.0.

**Mitigations, all starting at the first alpha rather than at release:** code-sign every build from day one, because SmartScreen reputation accrues over time and starting at beta is too late; no packers, no obfuscation, no anti-debugging (all raise heuristic scores); submit proactively to Microsoft's false-positive portal and maintain a submission channel; publish installer checksums.

**Constraint this creates:** Microsoft Store distribution is effectively unavailable — the app sandbox forbids global hooks. Direct signed download is the only channel. This also means the signing certificate is a hard cost that must be budgeted before release, which in turn makes the licensing question (§15.4) load-bearing rather than academic.

### 15.2 User trust — *highest product risk*

The core claim is "we watch your keyboard and don't record what you type." That is a claim a stranger has no way to verify from a binary.

Mitigations in the MVP: privacy-first onboarding before any collection, always-visible tracking state, a Privacy screen that reports live system state rather than marketing copy, complete deletion, and no network code paths at all.

**The strongest available mitigation is source availability.** For a product whose entire value proposition rests on an unverifiable claim, open-sourcing the capture and storage layers converts a promise into something a skeptic can check. This is a strategic decision to make deliberately before public posting, not by default afterward.

### 15.3 Technical — hook reliability

Windows silently uninstalls hooks whose callbacks exceed the low-level hook timeout, with no failure notification. Mitigated by the dedicated-thread design (FR-CAP-003/004), scheduled re-arming (FR-CAP-008), and Diagnostics visibility. Validated by the §11.6 soak before anything is built on top.

### 15.4 Business

No licensing or monetization position exists yet. This is not deferrable: it determines whether an EV signing certificate is affordable, whether open-sourcing is viable, and what the installer and About screen say. **Decision required before Milestone 6.**

### 15.5 Accessibility feasibility

§16 asserts screen-reader support, but Flutter's Windows accessibility support is uneven. Requirements stand, but a spike must validate them before any public accessibility claim is made. The heatmap's alternative table view is required regardless and is not contingent on screen-reader behavior.

---

## 16. Non-Functional Requirements

**Security.** No network communication in the core app. No listening sockets. Database in the per-user application-data directory, encrypted at rest with a key protected by the Windows user profile (see TDD §6.4, including its honest limits). No administrator privilege required. All shipped binaries and installers code-signed.

**Accessibility.** Full keyboard navigation; visible focus indicators; WCAG AA contrast in both themes; scalable text honoring Windows display scaling; no information conveyed by color alone; the heatmap must offer an equivalent table view.

**Logging.** Local only. Levels DEBUG/INFO/WARNING/ERROR/FATAL. Logs MUST NOT contain key identities, key counts that could be correlated to content, application paths in Private mode, or anything derived from typed input. Rotated with a size cap. Crash diagnostics are local files, surfaced in Diagnostics, and shared only by explicit user action.

**Updates.** Optional and user-initiated. The app is fully functional and never nags without a network connection. Migrations are forward-only and non-destructive; every release must upgrade cleanly from every prior shipped schema version.

**Internationalization.** UI strings externalized from the start even though MVP ships English-only. Keyboard layout modeled as data (§13).

---

## 17. Milestones

| # | Deliverable | Exit criteria |
|---|---|---|
| **M1** | Capture spike: native hook thread, ring buffer, FFI boundary, foreground tracking, tray | **72-hour soak, zero silent unhooks, verified counts, no perceptible latency, signed test binary passes clean Defender scan.** Failure here reopens the architecture before anything is built on it |
| **M2** | Core engine: normalization, repeat collapse, sessionization, aggregation, encrypted persistence, migrations | All §11.1 unit tests and §8.7 invariants pass; controlled input sequences reproduce exact expected counts |
| **M3** | Dashboard, Live Session, Keyboard heatmap | Dashboard p95 < 100 ms against 2 years of simulated data |
| **M4** | Sessions, Applications, detail views, exclusions | §11.3 Windows integration tests pass |
| **M5** | Onboarding, Privacy, Diagnostics, deletion, share card, tracking modes | Deletion verifiably empties the database; onboarding blocks all collection until consent |
| **M6** | Release: signed installer, migration path, documentation, licensing decision (§15.4) | §14.1 satisfied end to end |

**Primary risk:** reliable, low-overhead global capture across a correct native/Dart boundary.
**Primary product risk:** user trust in an unverifiable privacy claim.
**Next artifact:** `tdd_keysense.md`, then Milestone 1.

---

## 18. References

1. Flutter desktop support — https://docs.flutter.dev/platform-integration/desktop
2. Building Windows apps with Flutter — https://docs.flutter.dev/platform-integration/windows/building
3. Dart FFI / native interop — https://docs.flutter.dev/platform-integration/bind-native-code
4. `SetWindowsHookEx` — https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setwindowshookexw
5. `LowLevelKeyboardProc` — https://learn.microsoft.com/en-us/windows/win32/winmsg/lowlevelkeyboardproc
6. `SetWinEventHook` — https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setwineventhook
7. Run and RunOnce registry keys — https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys
8. `WTSRegisterSessionNotification` — https://learn.microsoft.com/en-us/windows/win32/api/wtsapi32/nf-wtsapi32-wtsregistersessionnotification
