# KeySense — Production-Ready Product Requirements Document

**Document:** `prd_keysense.md`  
**Product:** KeySense  
**Version:** 1.0  
**Status:** Production PRD  
**Target Platform:** Windows 10/11  
**Primary Framework:** Flutter Desktop  
**Primary Language:** Dart  
**Native Integration:** Win32 / FFI  
**Local Database:** SQLite  
**Connectivity:** Offline-first / local-only by default  
**Audience:** Product engineering, design, QA, security, and future contributors

---

## 1. Executive Summary

KeySense is a Windows desktop application that turns keyboard activity into useful, privacy-conscious analytics.

The product answers questions such as:

- How many keys have I pressed today?
- Which keys do I use most?
- How much do I use Backspace?
- How long are my typing sessions?
- What is my estimated typing speed?
- Which applications consume most of my keyboard activity?
- How does my keyboard usage differ between writing, coding, spreadsheets, and general browsing?
- Is my typing becoming faster and more consistent?
- Which fingers or key regions appear under- or over-utilized?

KeySense continuously observes keyboard activity in the background, aggregates events locally, groups activity into sessions, associates activity with the active application/window when possible, and presents the results through a desktop analytics interface.

The product is explicitly **not intended to be a conventional keylogger**. The default architecture stores derived statistics rather than raw text. Exact typed content, clipboard content, passwords, and full key-by-key transcripts are out of scope for the default product.

The central product principle is:

> **Observe keyboard behavior, not the user's private writing.**

---

# 2. Product Vision

KeySense should become a personal "keyboard observability" layer for Windows.

The long-term vision is to make keyboard activity measurable in the same way that fitness software makes physical activity measurable.

A user should be able to open KeySense and immediately understand:

1. how much they typed,
2. how they typed,
3. where the activity happened,
4. how that behavior changes over time,
5. and what actionable improvements can be made.

---

# 3. Problem Statement

Keyboard activity is one of the most frequent forms of interaction with a computer, yet users have almost no visibility into it.

A student may write thousands of characters while preparing an assignment without knowing:

- how many corrections were made,
- how much time was spent typing,
- which keys were overused,
- how often writing was interrupted,
- or how typing behavior changes between sessions.

A programmer may spend hours editing code without knowing how frequently:

- Backspace,
- Enter,
- Tab,
- brackets,
- parentheses,
- punctuation,
- or keyboard shortcuts

are being used.

Traditional typing tests provide a controlled score, but they do not explain how a person actually types during normal work.

KeySense addresses this gap with passive, local, continuous measurement.

---

# 4. Product Goals

## 4.1 Primary Goals

### G1 — Global keyboard measurement

Capture keyboard activity across the Windows desktop using a reliable system-level input mechanism.

### G2 — Lifetime keyboard statistics

Maintain aggregate counts for individual keys and key categories.

Examples:

- `A = 124,921`
- `Space = 381,420`
- `Backspace = 28,902`
- `Enter = 8,014`

### G3 — Automatic sessionization

Convert continuous activity into meaningful typing sessions based on configurable inactivity thresholds.

### G4 — Application-aware analytics

Associate activity with the foreground application and, when practical, its active window/document identifier.

### G5 — Useful analytics

Transform raw event information into:

- key frequency,
- session duration,
- typing speed estimates,
- correction ratio,
- keyboard heatmaps,
- application distribution,
- temporal trends,
- finger/hand estimates.

### G6 — Privacy-first behavior

Do not require storing actual typed text to deliver the core product.

### G7 — Low system impact

Operate continuously while using minimal CPU, memory, storage, and battery resources.

### G8 — Offline-first operation

Core features must function without an internet connection.

---

# 5. Product Non-Goals

The following are explicitly outside the default product scope.

## NG1 — Full text recording

KeySense does not store complete sentences, documents, passwords, chats, emails, or source code.

## NG2 — Clipboard monitoring

Clipboard contents are not collected.

## NG3 — Screen recording

Screenshots and screen recordings are not collected.

## NG4 — Keystroke injection

KeySense never simulates or modifies user keyboard input.

## NG5 — Behavioral surveillance

The product is not intended to provide employer-style employee surveillance.

## NG6 — Cloud dependency

Cloud services are not required for normal operation.

## NG7 — Cross-platform parity in V1

The first production target is Windows. macOS/Linux are future possibilities, not V1 requirements.

---

# 6. Target Users

## Persona A — Student / Writer

Needs:

- writing session statistics,
- keyboard usage,
- Backspace/correction analysis,
- typing consistency,
- daily writing volume.

Primary value:

> "How much and how efficiently did I write?"

## Persona B — Programmer

Needs:

- application-specific activity,
- shortcut frequency,
- punctuation and symbol usage,
- coding session statistics,
- keyboard heatmap.

Primary value:

> "How do I actually use my keyboard while programming?"

## Persona C — Power User

Needs:

- lifetime keyboard counts,
- trends,
- shortcuts,
- productivity insights,
- highly detailed filtering.

Primary value:

> "Give me a measurable picture of my computer interaction."

## Persona D — Typing Learner

Needs:

- WPM trends,
- correction ratio,
- finger/hand estimates,
- weak-key identification,
- progress tracking.

Primary value:

> "Help me improve my keyboard technique."

---

# 7. Product Principles

## P1 — Privacy by default

The minimum required data should be collected.

## P2 — Local first

The application should work completely without network access.

## P3 — Aggregated rather than raw

Store derived statistics wherever possible.

## P4 — Explainable metrics

Every analytics metric must have a clear definition.

## P5 — Passive interaction

The user should not have to start and stop a timer for normal tracking.

## P6 — Fast feedback

Current activity and today's summary should be visible immediately.

## P7 — No silent collection expansion

Adding a future raw-text or experimental collection capability must require explicit user consent.

---

# 8. Platform and Technical Constraints

Flutter provides native Windows desktop support and supports plugins and native interop. Windows APIs can be reached through Dart FFI, while packages such as `win32` can wrap Windows APIs. Flutter's current Windows documentation also supports building and distributing Windows applications through standard Windows tooling. See the implementation references in the final section. 

The global keyboard listener is a Windows-specific subsystem. The intended mechanism is a low-level Win32 keyboard hook using `WH_KEYBOARD_LL` via `SetWindowsHookEx`. The Windows API documentation describes `WH_KEYBOARD_LL` as a global hook and notes that the hook procedure must be installed carefully and kept responsive.

Startup registration can be implemented through the per-user Windows `Run` registry key, allowing the application to launch when the user logs in.

## Supported OS

V1:

- Windows 10 x64
- Windows 11 x64

Target architecture:

- x64

Future:

- Windows ARM64

---

# 9. System Architecture

```text
                       ┌───────────────────────┐
                       │       Windows OS      │
                       └───────────┬───────────┘
                                   │
                                   ▼
                       ┌───────────────────────┐
                       │ Win32 Keyboard Hook   │
                       │     WH_KEYBOARD_LL    │
                       └───────────┬───────────┘
                                   │
                              Raw event
                                   │
                                   ▼
                       ┌───────────────────────┐
                       │ Input Normalizer      │
                       │ - key identity        │
                       │ - modifiers           │
                       │ - repeat handling     │
                       │ - timestamp           │
                       └───────────┬───────────┘
                                   │
                                   ▼
                       ┌───────────────────────┐
                       │ Event Buffer / Queue  │
                       │ In-memory             │
                       └───────────┬───────────┘
                                   │
                 ┌─────────────────┼─────────────────┐
                 │                 │                 │
                 ▼                 ▼                 ▼
       ┌────────────────┐ ┌────────────────┐ ┌─────────────────┐
       │Session Manager │ │Stats Aggregator│ │Window Tracker   │
       └───────┬────────┘ └───────┬────────┘ └────────┬────────┘
               │                  │                   │
               └──────────────────┼───────────────────┘
                                  ▼
                       ┌───────────────────────┐
                       │ SQLite Persistence    │
                       └───────────┬───────────┘
                                   │
                                   ▼
                       ┌───────────────────────┐
                       │ Analytics Engine      │
                       └───────────┬───────────┘
                                   │
                                   ▼
                       ┌───────────────────────┐
                       │ Flutter Presentation  │
                       │ Dashboard / Charts    │
                       └───────────────────────┘
```

---

# 10. Architectural Layers

## 10.1 Presentation Layer

Flutter UI.

Responsibilities:

- navigation,
- dashboard rendering,
- charts,
- keyboard heatmap,
- filters,
- settings,
- onboarding,
- state presentation.

The presentation layer must never directly access Win32 APIs or SQL.

## 10.2 Application Layer

Use cases such as:

- StartTracking
- StopTracking
- CreateSession
- CloseSession
- GetDashboardSummary
- GetKeyStatistics
- GetApplicationStatistics
- GetDocumentStatistics
- ExportStatistics
- ChangeTrackingSettings
- ResetStatistics

## 10.3 Domain Layer

Entities and business rules:

- KeyEvent
- KeyDefinition
- TypingSession
- ApplicationContext
- DocumentContext
- KeyStatistic
- DailyStatistic
- ProductivityMetric

## 10.4 Infrastructure Layer

Implement:

- Windows keyboard hook,
- foreground-window tracker,
- startup integration,
- SQLite repository,
- filesystem export,
- application lifecycle,
- Windows-specific shell/tray integration.

---

# 11. Core Domain Entities

## 11.1 KeyDefinition

Represents a normalized keyboard key.

Fields:

- `keyCode`
- `logicalName`
- `displayLabel`
- `category`
- `fingerAssignment`
- `handAssignment`

Examples:

```text
A
Space
Backspace
Enter
LeftShift
RightShift
Ctrl
Alt
ArrowUp
F1
```

## 11.2 KeyEvent

Represents a transient input event.

Fields:

- eventId
- timestamp
- keyCode
- logicalKey
- scanCode
- isKeyDown
- isInjected
- modifierState
- applicationId
- windowContextId

A key event is an implementation-level event and is not required to be permanently stored.

## 11.3 TypingSession

Fields:

- sessionId
- startAt
- lastActivityAt
- endAt
- durationSeconds
- totalKeyPresses
- characterLikePresses
- spacePresses
- backspacePresses
- enterPresses
- estimatedWords
- estimatedWpm
- correctionRatio
- applicationId
- windowContextId

## 11.4 ApplicationContext

Fields:

- applicationId
- processName
- executablePath
- displayName
- firstSeenAt
- lastSeenAt

## 11.5 WindowContext

Fields:

- windowContextId
- applicationId
- windowTitle
- normalizedDocumentName
- firstSeenAt
- lastSeenAt

Important:

A window title is not guaranteed to uniquely identify a document.

Therefore the field must be treated as an observation rather than a guaranteed file identity.

---

# 12. Event Capture Requirements

## FR-CAP-001

The application SHALL capture global keyboard key-down events while tracking is enabled.

## FR-CAP-002

The application SHALL distinguish keys by stable normalized identity.

Example:

- `LeftShift`
- `RightShift`

must not collapse into one key unless the user enables a combined view.

## FR-CAP-003

The hook SHALL forward events to the application without blocking the Windows hook callback.

## FR-CAP-004

The hook callback SHALL perform minimal work.

The hook callback MUST NOT:

- write to SQLite,
- perform synchronous filesystem I/O,
- render UI,
- perform expensive analytics,
- execute network requests.

## FR-CAP-005

Events SHALL be placed into an in-memory queue for asynchronous processing.

## FR-CAP-006

Injected keyboard events SHALL be identifiable and configurable.

Default behavior:

- exclude synthetic/injected input from standard human typing statistics.

## FR-CAP-007

Auto-repeat behavior SHALL be explicitly defined.

V1 default:

- count each key-down event delivered by Windows;
- allow later analytics to distinguish repeated holds if raw timing metadata is retained temporarily.

---

# 13. Event Normalization

Raw Windows keyboard input must be normalized before it enters analytics.

Normalization fields:

```text
physical key
logical key
scan code
virtual key code
modifier state
repeat state
injected state
timestamp
```

Normalization must preserve enough information to distinguish:

- left/right modifiers,
- punctuation,
- number-row symbols,
- navigation keys,
- function keys.

---

# 14. Sessionization

## Default Session Rule

A typing session begins when:

```text
trackingEnabled == true
AND
a qualifying key event arrives
AND
there is no active session
```

A session remains active while input continues.

A session ends when:

```text
currentTime - lastQualifyingKey >= idleTimeout
```

Default:

```text
idleTimeout = 2 minutes
```

Configurable range:

```text
30 seconds – 30 minutes
```

## Session restart

If input resumes after the idle timeout:

- close previous session,
- start a new session.

## Session switching by application

Changing applications does not automatically end a session.

Instead, activity is partitioned internally by application context.

This supports a real-world workflow such as:

```text
Word → Browser → Word
```

without artificially creating many short sessions.

---

# 15. Application Detection

The active foreground window should be sampled when a keyboard event occurs or when the foreground window changes.

Required data:

- process ID
- executable name
- application display name
- window title

Potential Windows APIs:

- `GetForegroundWindow`
- `GetWindowText`
- `GetWindowThreadProcessId`

## Application identity

Primary stable identity:

```text
process executable path
```

Secondary identity:

```text
process name
```

Display identity:

```text
friendly application name
```

---

# 16. Document Detection

Document identification is inherently best-effort.

For many applications, the window title contains the active document.

Examples:

```text
Assignment10.docx - Microsoft Word
Budget.xlsx - Excel
main.dart - Visual Studio Code
notes.txt - Notepad
```

KeySense may attempt to extract the document-like portion.

## Requirements

### FR-DOC-001

The system SHALL preserve the original window title.

### FR-DOC-002

The system MAY derive a normalized display name.

### FR-DOC-003

The normalized name SHALL NOT be treated as a guaranteed file identity.

### FR-DOC-004

The system SHALL support application-specific parsing rules.

### FR-DOC-005

When parsing is uncertain, the product SHALL show:

```text
Unknown document
```

rather than inventing an identity.

---

# 17. Core Statistics

## 17.1 Key Frequency

For every normalized key:

```text
count(key)
```

Example:

```text
Space      842,221
A          128,731
E          164,223
Backspace   43,210
Enter       21,871
```

## 17.2 Key Category Frequency

Categories:

- letters,
- numbers,
- punctuation,
- whitespace,
- modifiers,
- navigation,
- function keys,
- system keys.

## 17.3 Modifier Statistics

Track:

- Ctrl
- Shift
- Alt
- Windows key
- Caps Lock
- combinations.

Examples:

```text
Ctrl+C
Ctrl+V
Ctrl+Z
Ctrl+S
Shift+Tab
Alt+Tab
```

---

# 18. Typing Speed

WPM must be clearly labeled as an estimate when derived from global keyboard activity.

Standard approximation:

```text
5 characters = 1 word
```

For a session:

```text
estimatedWords = characterLikePresses / 5

wpm = estimatedWords / (activeTypingMinutes)
```

The system should exclude obvious non-text keys from the character estimate.

For example:

- Shift → excluded
- Ctrl → excluded
- Arrow keys → excluded
- Function keys → excluded

Space may contribute to word estimation depending on the implementation.

The UI must explain that WPM is estimated from keyboard activity and is not equivalent to a controlled typing test.

---

# 19. Correction Metrics

Backspace is a primary proxy for correction behavior.

## Backspace Ratio

```text
backspaceRatio =
backspaceCount / max(characterLikePresses, 1)
```

Example:

```text
Characters: 10,000
Backspaces: 400
Correction ratio: 4%
```

The metric MUST NOT be described as true typing "accuracy" because Backspace does not prove that an error occurred.

Preferred terminology:

- correction ratio,
- deletion rate,
- Backspace intensity.

Avoid:

- exact accuracy.

---

# 20. Word-Level Analytics

Word analytics present a privacy challenge.

## V1

No raw words are persisted.

The system may compute:

- estimated words typed,
- average characters between spaces,
- space frequency,
- correction frequency.

## Future opt-in mode

A clearly disclosed experimental mode may calculate temporary in-memory word statistics, with:

- explicit opt-in,
- no permanent raw text storage by default,
- clear privacy warnings,
- a dedicated data deletion control.

---

# 21. Keyboard Heatmap

The application SHALL provide a visual keyboard.

Every key is mapped to a normalized intensity:

```text
intensity =
keyCount / maximumVisibleKeyCount
```

The heatmap SHALL support:

- lifetime,
- today,
- this week,
- this month,
- selected session,
- selected application.

The visualization MUST include a legend.

Example:

```text
Low ─────────────── High
```

---

# 22. Finger Mapping

KeySense can map standard QWERTY keys to approximate fingers.

Example:

```text
Q A Z → Left Pinky
W S X → Left Ring
E D C → Left Middle
R F V T G B → Left Index

Y H N U J M → Right Index
I K , → Right Middle
O L . → Right Ring
P ; / → Right Pinky
```

This is an approximation and SHALL be described as such.

## Finger analytics

Calculate:

- total presses,
- percentage share,
- hand balance,
- finger balance,
- key coverage.

---

# 23. Productivity Analytics

Productivity is intentionally presented as descriptive rather than as a judgment.

## Metrics

- active typing time,
- number of sessions,
- average session duration,
- longest session,
- keys per minute,
- estimated words,
- correction ratio,
- application distribution,
- hourly activity,
- daily consistency.

Avoid defining a single "productivity score" in V1 unless the formula is transparent and user-configurable.

---

# 24. Dashboard Requirements

The dashboard is the primary screen.

## Top-level cards

Required:

1. Keys Today
2. Estimated Words
3. Active Typing Time
4. Current / Last WPM
5. Sessions
6. Backspace Ratio

## Secondary visualizations

- Typing activity over time
- Keyboard heatmap
- Application distribution
- Top keys
- Recent sessions
- Hand/finger usage

## Current-state area

Show:

```text
Tracking: ON
Current application: Microsoft Word
Current session: 18m 42s
Current estimated WPM: 67
```

The dashboard MUST make tracking state obvious.

---

# 25. Live Session Screen

Displays near-real-time data.

Required:

- session timer,
- keys pressed,
- estimated WPM,
- correction ratio,
- top keys,
- current application,
- current document context,
- session timeline.

Optional:

- real-time keyboard heatmap,
- recent key category distribution.

---

# 26. Session History

Columns:

- date,
- start time,
- duration,
- application,
- document,
- keys,
- estimated words,
- WPM,
- Backspace count.

Features:

- search,
- date filtering,
- application filtering,
- minimum duration filtering,
- sort,
- session detail view.

---

# 27. Application Analytics

For each application:

```text
Total keys
Active typing time
Sessions
Estimated words
Backspaces
Average WPM
```

Example:

```text
Microsoft Word
42,871 keys
2h 14m
31 sessions
8,200 words
3.8% correction ratio
```

---

# 28. Document Analytics

For each detected document context:

- total key presses,
- estimated words,
- duration,
- WPM,
- Backspace count,
- key distribution,
- activity history.

Important:

Document data should be presented with a confidence indicator if detection was inferred from window title.

---

# 29. Reports

V1 export formats:

- CSV
- JSON

Future:

- PDF

Exports MUST contain statistics only unless an explicitly approved future mode introduces another data category.

Recommended CSV files:

```text
key_statistics.csv
session_statistics.csv
application_statistics.csv
document_statistics.csv
daily_statistics.csv
```

---

# 30. Filters

Global analytics filters:

- Today
- Yesterday
- Last 7 days
- Last 30 days
- This year
- All time
- Custom range

Secondary filters:

- application,
- document,
- session,
- key category,
- keyboard side,
- finger.

Filters should be combinable.

---

# 31. Search

Search entities:

- applications,
- documents,
- sessions,
- keys.

Search should be case-insensitive.

Document search should operate over the stored display/normalized title, not raw text.

---

# 32. Notifications

V1 notifications should be minimal.

Allowed:

- tracking started after Windows login,
- unusual service failure,
- storage issue,
- export completed.

Optional:

- typing goal reached,
- daily summary.

No notification should reveal potentially sensitive window titles unless the user has enabled such notifications.

---

# 33. System Tray

KeySense SHALL support a Windows system tray presence.

Tray actions:

- Open KeySense
- Pause Tracking
- Resume Tracking
- Tracking Status
- Settings
- Exit

The application should be able to continue collecting statistics while its main window is closed.

---

# 34. Auto-Start

The application SHALL support:

```text
Start KeySense when I sign in to Windows
```

Default:

```text
Enabled after onboarding only if user explicitly accepts.
```

The product should use a standard Windows startup mechanism.

The recommended V1 implementation is the per-user `Run` registry key rather than requiring administrator privileges.

---

# 35. Pause / Resume

Users SHALL be able to pause tracking.

Pause sources:

- system tray,
- dashboard,
- keyboard shortcut,
- settings.

Pause state must be persistent.

The user must be able to clearly distinguish:

```text
Tracking ON
Tracking PAUSED
Tracking ERROR
```

---

# 36. Onboarding

The first-run experience MUST explain:

1. what KeySense does,
2. that keyboard activity is monitored,
3. what data is stored,
4. what data is not stored,
5. that tracking is local by default,
6. how to pause tracking,
7. how to delete data.

The final onboarding step should allow the user to explicitly enable tracking.

Recommended onboarding sequence:

```text
Welcome
   ↓
What KeySense Measures
   ↓
Privacy Model
   ↓
Startup Option
   ↓
Tracking Enabled
```

---

# 37. Privacy Dashboard

A dedicated privacy page SHALL show:

```text
Tracking
Enabled

Raw text
Not stored

Clipboard
Not collected

Screenshots
Not collected

Network sync
Disabled

Database
Stored locally
```

This transparency is a product feature, not merely legal copy.

---

# 38. Data Retention

Default retention:

- aggregate statistics: indefinite until deleted,
- sessions: configurable,
- application/document metadata: configurable.

Settings:

```text
Keep session history:
30 days
90 days
1 year
Forever
```

Aggregate lifetime statistics should be retained only if the user chooses to keep lifetime statistics.

---

# 39. Data Deletion

Users SHALL be able to:

- delete today's statistics,
- delete selected sessions,
- delete all application/document history,
- delete all data.

"Delete all data" must remove local database records and associated backups/export caches created by KeySense.

A confirmation dialog is required.

---

# 40. Database Design

Recommended SQLite schema:

```sql
CREATE TABLE applications (
    id INTEGER PRIMARY KEY,
    process_name TEXT NOT NULL,
    executable_path TEXT,
    display_name TEXT NOT NULL,
    first_seen_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL,
    UNIQUE(executable_path)
);

CREATE TABLE window_contexts (
    id INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL,
    window_title TEXT NOT NULL,
    normalized_document_name TEXT,
    first_seen_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL,
    FOREIGN KEY(application_id) REFERENCES applications(id)
);

CREATE TABLE sessions (
    id INTEGER PRIMARY KEY,
    started_at INTEGER NOT NULL,
    ended_at INTEGER,
    duration_seconds INTEGER NOT NULL DEFAULT 0,
    total_key_presses INTEGER NOT NULL DEFAULT 0,
    character_like_presses INTEGER NOT NULL DEFAULT 0,
    space_count INTEGER NOT NULL DEFAULT 0,
    backspace_count INTEGER NOT NULL DEFAULT 0,
    enter_count INTEGER NOT NULL DEFAULT 0,
    estimated_words REAL NOT NULL DEFAULT 0,
    estimated_wpm REAL NOT NULL DEFAULT 0,
    correction_ratio REAL NOT NULL DEFAULT 0,
    application_id INTEGER,
    window_context_id INTEGER,
    FOREIGN KEY(application_id) REFERENCES applications(id),
    FOREIGN KEY(window_context_id) REFERENCES window_contexts(id)
);

CREATE TABLE session_key_statistics (
    session_id INTEGER NOT NULL,
    key_name TEXT NOT NULL,
    key_count INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY(session_id, key_name),
    FOREIGN KEY(session_id) REFERENCES sessions(id)
);

CREATE TABLE daily_key_statistics (
    date_key TEXT NOT NULL,
    key_name TEXT NOT NULL,
    key_count INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY(date_key, key_name)
);

CREATE TABLE daily_statistics (
    date_key TEXT PRIMARY KEY,
    total_key_presses INTEGER NOT NULL DEFAULT 0,
    character_like_presses INTEGER NOT NULL DEFAULT 0,
    estimated_words REAL NOT NULL DEFAULT 0,
    active_seconds INTEGER NOT NULL DEFAULT 0,
    sessions_count INTEGER NOT NULL DEFAULT 0,
    backspace_count INTEGER NOT NULL DEFAULT 0,
    enter_count INTEGER NOT NULL DEFAULT 0,
    space_count INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE app_daily_statistics (
    date_key TEXT NOT NULL,
    application_id INTEGER NOT NULL,
    key_count INTEGER NOT NULL DEFAULT 0,
    active_seconds INTEGER NOT NULL DEFAULT 0,
    sessions_count INTEGER NOT NULL DEFAULT 0,
    backspace_count INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY(date_key, application_id)
);

CREATE TABLE settings (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL
);
```

The production implementation may refine this schema, but analytics requirements must remain stable.

---

# 41. Data Pipeline

The preferred pipeline is:

```text
Win32 Hook
   ↓
Event Normalizer
   ↓
In-Memory Queue
   ↓
Session / Context Processor
   ↓
Aggregation Buffer
   ↓
SQLite Batch Writer
```

## Persistence strategy

Do not write each event as an individual database transaction.

Instead:

- accumulate statistics in memory,
- flush batched updates periodically,
- flush on session closure,
- flush on application shutdown,
- recover safely after unexpected shutdown.

Suggested default flush interval:

```text
1 second
```

This is a tunable engineering parameter.

---

# 42. Crash Safety

On unexpected termination:

- buffered events may be lost,
- persisted statistics must remain consistent.

The product should prioritize database integrity over perfect event preservation.

A small loss of the last buffered events is acceptable.

Corrupting the user's database is not acceptable.

---

# 43. Storage and Resource Targets

Target steady-state footprint:

### CPU

Idle:

```text
< 1% average on a modern desktop
```

Active typing:

```text
< 3% average
```

These are engineering targets rather than guaranteed values.

### Memory

Target:

```text
< 100 MB working set
```

### Disk

Normal database growth should be small because raw key events are not stored permanently.

---

# 44. Accessibility Requirements

The UI SHALL support:

- keyboard navigation,
- visible focus states,
- adequate color contrast,
- scalable text,
- no chart information represented only by color,
- screen-reader meaningful labels where Flutter/Windows accessibility permits.

The keyboard heatmap must provide an alternative text/table view.

---

# 45. UI/UX Requirements

Design language:

- Windows/Fluent-inspired,
- modern analytics dashboard,
- premium but restrained,
- dark mode first,
- light mode supported,
- clear hierarchy,
- responsive desktop layout.

Recommended:

- 8 px spacing system,
- 12–20 px card radius,
- Segoe UI or Inter,
- subtle elevation,
- minimal ornamentation.

Avoid:

- excessive glassmorphism,
- overloaded dashboards,
- unnecessary animations,
- bright gradients behind dense analytical content.

---

# 46. Navigation

Primary navigation:

```text
Dashboard
Live Session
Keyboard
Sessions
Applications
Documents
Productivity
Reports
Settings
```

Secondary utilities:

```text
Global Search
Date Filter
Tracking Toggle
System Tray
```

---

# 47. Dashboard Empty States

If no activity exists:

```text
No keyboard activity yet.

Start typing and KeySense will build your personal keyboard profile.
```

If tracking is paused:

```text
Tracking is paused.

Resume tracking to continue collecting keyboard statistics.
```

If permissions/hook initialization fail:

```text
Keyboard monitoring is unavailable.

KeySense could not initialize its Windows keyboard monitor.
[Retry]
[Open Diagnostics]
```

---

# 48. Diagnostics

A diagnostics screen should show:

```text
Keyboard Hook        Healthy
Window Tracking      Healthy
SQLite               Healthy
Startup              Enabled
System Tray          Healthy
Last Event           12:41:32
Database Size        2.4 MB
```

Optional diagnostic information:

- hook initialization timestamp,
- last successful database write,
- queue depth,
- dropped events,
- database error count.

Diagnostics should not expose raw typed content.

---

# 49. Error Handling

## Keyboard hook failure

Retry with exponential backoff.

If persistent:

- show tracking as `ERROR`,
- notify user,
- expose diagnostic information.

## Database unavailable

Fallback:

- retain a bounded in-memory aggregation buffer,
- retry database access,
- warn user if the failure persists.

## Corrupt database

Steps:

1. stop writes,
2. create backup,
3. attempt integrity check,
4. attempt recovery,
5. if recovery fails, create a fresh database,
6. provide a diagnostic report.

## Startup failure

The application should still launch manually and provide a fix option.

---

# 50. Security Requirements

## SEC-001

No network communication is required for the core application.

## SEC-002

No keyboard content is transmitted over the network.

## SEC-003

The application SHALL not expose the local database over a network socket.

## SEC-004

Database files should be stored in the standard per-user application-data location.

## SEC-005

Sensitive settings SHALL not contain secrets.

## SEC-006

No admin privilege is required for normal tracking.

## SEC-007

Updates and installers should be code-signed for production distribution.

---

# 51. Threat Model

Potential threats:

### T1 — Malware impersonation

An attacker could create a fake KeySense installer.

Mitigation:

- signed installer,
- signed executable,
- official release channel,
- checksum publication.

### T2 — Local database exposure

Anyone with local access to the user's account might inspect the database.

Mitigation:

- do not store raw text,
- minimize metadata,
- optionally support local encryption in a future version.

### T3 — Accidental sensitive metadata collection

Window titles may expose private document names.

Mitigation:

- configurable application exclusions,
- document tracking toggle,
- title anonymization option,
- explicit privacy UI.

### T4 — Misuse as surveillance software

Mitigation:

- no hidden mode,
- persistent tracking indicator,
- clear onboarding,
- pause control,
- privacy documentation.

---

# 52. Application Exclusions

Users SHALL be able to exclude applications.

Example:

```text
Exclude password managers
Exclude banking applications
Exclude messaging applications
Exclude selected apps
```

When excluded:

- keyboard activity from that application is not included in application/document statistics,
- aggregate keyboard tracking behavior must be clearly defined.

Recommended V1 behavior:

- exclude events completely from all KeySense metrics while an excluded application is foreground.

---

# 53. Tracking Modes

## Standard

Collect:

- key counts,
- session metrics,
- application context,
- window metadata.

## Private

Collect:

- global aggregate keyboard counts only,
- no application/document association.

## Paused

Collect nothing.

The user can switch modes without restarting the application.

---

# 54. Analytics Accuracy Policy

Metrics derived from passive keyboard monitoring must be labeled appropriately.

For example:

Preferred:

> Estimated WPM

Avoid:

> Your exact WPM

Preferred:

> Backspace ratio

Avoid:

> Typing accuracy

Preferred:

> Approximate finger usage

Avoid:

> Exact finger performance

This is especially important because passive activity differs from controlled typing tests.

---

# 55. Analytics Insight Engine

V1 should use deterministic rules rather than opaque AI.

Example insight:

```text
You used Backspace 18% less this week than last week.
```

Example:

```text
Microsoft Word accounts for 43% of your keyboard activity this month.
```

Example:

```text
Your average typing session increased from 18m to 24m.
```

Example:

```text
Your left-hand keys account for 54% of keyboard activity.
```

AI-generated insights are future scope.

---

# 56. Performance Analytics

KeySense should maintain a small set of pre-aggregated views to avoid expensive scans of the entire database.

Recommended:

- daily aggregates,
- application daily aggregates,
- session aggregates,
- key frequency aggregates.

Dashboard queries should normally execute in milliseconds for a typical personal dataset.

---

# 57. Database Indexing

Recommended indexes:

```sql
CREATE INDEX idx_sessions_started_at
ON sessions(started_at);

CREATE INDEX idx_sessions_application
ON sessions(application_id);

CREATE INDEX idx_sessions_window
ON sessions(window_context_id);

CREATE INDEX idx_window_application
ON window_contexts(application_id);

CREATE INDEX idx_app_daily_application
ON app_daily_statistics(application_id);
```

---

# 58. Testing Strategy

## Unit tests

Required for:

- key normalization,
- key category classification,
- finger mapping,
- sessionization,
- WPM calculation,
- correction ratio,
- aggregation,
- filter logic.

## Integration tests

Required for:

- SQLite repositories,
- migration logic,
- export files,
- startup settings,
- application detection.

## Windows integration tests

Required for:

- global keyboard hook,
- foreground window detection,
- modifier identification,
- application switching,
- tray behavior,
- startup registration.

## UI tests

Required for:

- onboarding,
- tracking toggle,
- dashboard,
- filters,
- session detail,
- settings,
- data deletion.

---

# 59. Test Scenarios

### TS-001 — Basic letter

Press `A`.

Expected:

```text
A += 1
```

### TS-002 — Space

Press Space.

Expected:

```text
Space += 1
```

### TS-003 — Backspace

Press Backspace.

Expected:

```text
Backspace += 1
```

### TS-004 — Left vs Right Shift

Press both.

Expected:

```text
LeftShift += 1
RightShift += 1
```

### TS-005 — Session creation

Press a key while no active session exists.

Expected:

```text
new session created
```

### TS-006 — Idle timeout

Stop typing for two minutes.

Expected:

```text
session closes
```

### TS-007 — Resume

Press a key after timeout.

Expected:

```text
new session begins
```

### TS-008 — Application switch

Type in Word, switch to Chrome, type again.

Expected:

- same overall session may remain active,
- statistics split correctly by application context.

### TS-009 — Excluded application

Type in an excluded application.

Expected:

```text
no statistics recorded
```

### TS-010 — Restart

Restart Windows.

Expected:

- KeySense starts automatically if enabled,
- tracking state is restored,
- new activity is recorded.

### TS-011 — Database failure

Simulate write failure.

Expected:

- UI remains responsive,
- bounded memory buffer is used,
- error becomes visible in diagnostics.

### TS-012 — Data deletion

Delete all data.

Expected:

```text
database contains no user statistics
```

---

# 60. Definition of Done — V1

V1 is complete when:

- global keyboard events are captured reliably,
- keyboard data is normalized,
- events are aggregated without writing every key event individually,
- sessions are created and closed correctly,
- foreground applications are tracked,
- window titles are stored,
- document-like identifiers are extracted on supported applications,
- dashboard metrics are available,
- keyboard heatmap works,
- session history works,
- application analytics works,
- settings work,
- pause/resume works,
- system tray works,
- auto-start works,
- data export works,
- full data deletion works,
- database migrations work,
- crash recovery works,
- unit/integration/UI tests pass,
- a signed Windows installer can be built,
- the app operates without network access,
- privacy messaging is present before tracking begins.

---

# 61. V1 Feature Priority

## P0 — Must Have

- Windows keyboard hook
- Keyboard aggregation
- SQLite
- Sessions
- Application tracking
- Dashboard
- Lifetime statistics
- Daily statistics
- Pause/resume
- System tray
- Auto-start
- Privacy onboarding
- Data deletion

## P1 — Should Have

- Keyboard heatmap
- Application analytics
- Document analytics
- Session history
- CSV export
- JSON export
- Finger analytics
- Dark/light theme
- Application exclusions
- Diagnostics

## P2 — Nice to Have

- Shortcut analysis
- Typing goals
- Advanced productivity insights
- PDF reports
- AI summaries
- Cloud sync

---

# 62. Release Strategy

## Alpha

Audience:

- developer,
- controlled testing.

Focus:

- keyboard hook reliability,
- CPU usage,
- database correctness.

## Beta

Audience:

- small group of trusted users.

Focus:

- analytics accuracy,
- UX,
- privacy controls,
- long-running stability.

## Production

Requirements:

- signed release,
- installer,
- rollback/update strategy,
- privacy policy,
- documented data behavior,
- crash diagnostics,
- tested migration path.

---

# 63. Update Strategy

The updater must:

1. preserve user data,
2. migrate database schemas,
3. fail safely,
4. allow rollback when practical.

Database migrations must never be destructive by default.

---

# 64. Logging

Application logs should be stored locally.

Log levels:

- DEBUG
- INFO
- WARNING
- ERROR
- FATAL

Logs MUST NOT contain:

- raw typed characters,
- full window titles when privacy-sensitive mode is enabled,
- passwords,
- clipboard data.

Recommended diagnostic fields:

```text
timestamp
subsystem
event
error code
duration
```

---

# 65. Observability

Because KeySense is local-first, observability is primarily local.

Useful counters:

- events received,
- events dropped,
- database writes,
- database errors,
- hook restarts,
- active session count,
- queue depth.

These counters may be shown in diagnostics.

No external telemetry should be required.

---

# 66. Recommended Flutter Project Structure

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme/
│
├── core/
│   ├── error/
│   ├── logging/
│   ├── result/
│   ├── time/
│   └── utilities/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── services/
│
├── application/
│   ├── use_cases/
│   ├── session/
│   ├── analytics/
│   └── settings/
│
├── infrastructure/
│   ├── database/
│   ├── windows/
│   │   ├── keyboard_hook/
│   │   ├── foreground_window/
│   │   ├── startup/
│   │   └── tray/
│   └── repositories/
│
├── presentation/
│   ├── dashboard/
│   ├── live_session/
│   ├── keyboard/
│   ├── sessions/
│   ├── applications/
│   ├── documents/
│   ├── productivity/
│   ├── reports/
│   ├── settings/
│   └── widgets/
│
└── main.dart
```

---

# 67. State Management

The implementation may use Riverpod or another established state management solution.

Recommended:

- Riverpod for dependency injection and state,
- immutable view state,
- repositories exposed through providers,
- asynchronous use cases,
- no SQL directly in widgets.

UI state should be separated from domain state.

---

# 68. Dependency Injection

Dependencies should be injectable.

Examples:

```text
KeyboardMonitor
WindowTracker
SessionRepository
StatisticsRepository
SettingsRepository
ExportService
StartupService
```

This enables:

- unit testing,
- fake implementations,
- Windows integration isolation.

---

# 69. Windows Native Boundary

Keep all Windows-specific APIs behind interfaces.

Example:

```dart
abstract interface class KeyboardMonitor {
  Stream<KeyboardEvent> get events;

  Future<void> start();

  Future<void> stop();

  bool get isRunning;
}
```

Windows implementation:

```text
Win32KeyboardMonitor
```

Test implementation:

```text
FakeKeyboardMonitor
```

This keeps the rest of the application platform-independent.

---

# 70. Keyboard Hook Design

Recommended flow:

```text
Windows Hook Callback
        ↓
Extract minimal event metadata
        ↓
Native/Dart callback boundary
        ↓
Event stream
        ↓
Dart processor
```

The hook callback must not execute heavy Dart/business operations synchronously if doing so can interfere with the hook's responsiveness.

A dedicated native/FFI boundary may be used when profiling shows that direct callbacks are insufficient.

---

# 71. Window Tracking Design

A window tracker should expose:

```dart
abstract interface class ForegroundWindowTracker {
  Future<WindowContextSnapshot?> getCurrentWindow();

  Stream<WindowContextSnapshot> get changes;
}
```

The implementation can cache the last active process/window and avoid repeatedly querying expensive metadata when the foreground window has not changed.

---

# 72. Database Repository Design

Example interfaces:

```dart
abstract interface class StatisticsRepository {
  Future<void> incrementKey(
    String keyName,
    int delta,
  );

  Future<KeyStatistics> getKeyStatistics(
    StatisticsRange range,
  );

  Future<DashboardSummary> getDashboardSummary(
    StatisticsRange range,
  );
}
```

Repositories must own SQL.

---

# 73. Data Consistency

Aggregates must remain internally consistent.

For example:

```text
totalKeyPresses
>=
characterLikePresses

totalKeyPresses
=
sum(normalized key counts)
```

Where applicable.

Invariant checks should exist in tests.

---

# 74. Time Handling

Store timestamps internally as UTC.

Convert to local time only for presentation.

Date grouping must use the user's selected/local timezone.

Avoid using local wall-clock timestamps as the database's canonical event time.

---

# 75. International Keyboard Support

V1 primary target:

- US QWERTY layout

Architecture should not hard-code the entire product to one physical keyboard layout.

Future:

- UK QWERTY
- German QWERTZ
- French AZERTY
- configurable layouts.

Key identity should distinguish physical key position from translated character where possible.

---

# 76. Keyboard Layout Abstraction

The model should support:

```text
KeyboardLayout
    name
    rows
    keys
    geometry
    fingerMap
```

A heatmap renderer receives layout metadata rather than assuming a fixed widget structure.

---

# 77. Application Exclusion Rules

Exclusions may match:

- executable path,
- process name,
- application identity.

Example:

```text
1Password.exe
KeePass.exe
banking-browser-instance
```

The UI should provide:

```text
Add application to excluded list
```

---

# 78. Sensitive Application Presets

The product may include optional presets such as:

- password managers,
- finance/banking applications,
- private messaging applications.

Presets should be editable.

The product must not claim that a preset is complete or guarantees protection from all sensitive activity.

---

# 79. Privacy Mode Semantics

When Private Mode is enabled:

```text
global key counts = YES
application associations = NO
document associations = NO
window titles = NO
```

This mode provides a useful compromise for users who want keyboard statistics but not context metadata.

---

# 80. Data Export Security

Exports should:

- be generated only after explicit user action,
- show destination path,
- warn that exported data may contain application/document names,
- never upload automatically.

---

# 81. Product Metrics

Since KeySense is privacy-first, internal product metrics must not depend on cloud telemetry.

Local product health indicators:

- startup success,
- hook availability,
- database health,
- crash-free local sessions where technically feasible.

For a future cloud version, telemetry would require separate explicit consent.

---

# 82. Success Criteria

KeySense succeeds when users can reliably answer:

> "What does my keyboard usage actually look like?"

The MVP is considered valuable if a user can:

1. install KeySense,
2. enable tracking,
3. continue normal computer work,
4. return later,
5. immediately see meaningful keyboard statistics,
6. inspect a session,
7. inspect an application,
8. understand their keyboard heatmap,
9. export their results,
10. delete their data.

---

# 83. Future Product Directions

## F1 — Typing Coach

Detect recurring patterns such as:

- high correction rate,
- slow key transitions,
- weak finger coverage,
- excessive same-finger use.

## F2 — Key Transition Analytics

Calculate common transitions:

```text
T → H
H → E
E → Space
```

This could reveal individual typing patterns without storing complete text.

## F3 — Shortcut Intelligence

Analyze:

```text
Ctrl+C
Ctrl+V
Ctrl+Z
Ctrl+S
Alt+Tab
```

and show workflow statistics.

## F4 — Custom Keyboard Layouts

Support:

- QWERTY,
- QWERTZ,
- AZERTY,
- Colemak,
- Dvorak.

## F5 — Mechanical Keyboard Analytics

Optional integration with supported hardware could add:

- switch types,
- key actuation counters,
- keyboard profiles.

## F6 — AI Insights

An optional local/remote AI layer could summarize trends.

Example:

> "Your typing volume increased 17% this week, but your correction ratio also increased from 3.1% to 4.8%."

Any future AI feature must inherit the same privacy constraints.

---

# 84. Open Engineering Questions

These are intentionally deferred decisions to be resolved during implementation.

## OQ1

Should key repeat events count individually or be collapsed into a single press with repeat duration?

Recommended V1:

Count delivered key-down events but preserve enough metadata to allow future repeat analysis.

## OQ2

Should switching applications split a session?

Recommended:

No. Maintain one session with segmented context.

## OQ3

Should document title changes split a session?

Recommended:

No. Treat them as context changes within a session.

## OQ4

Should private/incognito browser windows be automatically excluded?

Recommended:

Do not assume private mode is reliably detectable across all applications. Provide explicit application/process exclusions.

## OQ5

Should keyboard layout be detected automatically?

Recommended:

Detect when practical, but expose manual layout selection.

---

# 85. Implementation Milestones

## Milestone 1 — Technical Spike

Deliver:

- Flutter Windows shell,
- Win32 keyboard hook proof of concept,
- foreground window detection,
- SQLite connection,
- system tray proof of concept.

Exit criteria:

- keys are captured reliably for multiple hours,
- no visible typing interference,
- no crashes under normal switching.

## Milestone 2 — Core Tracking Engine

Deliver:

- normalization,
- queue,
- sessionization,
- aggregation,
- persistence.

Exit criteria:

- deterministic unit tests pass,
- aggregate totals are consistent,
- controlled test sequences reproduce expected counts.

## Milestone 3 — Dashboard

Deliver:

- dashboard,
- key statistics,
- daily statistics,
- session list,
- live session.

## Milestone 4 — Context Analytics

Deliver:

- application analytics,
- document inference,
- exclusions,
- filters.

## Milestone 5 — Privacy and Reliability

Deliver:

- onboarding,
- privacy mode,
- data deletion,
- diagnostics,
- database recovery.

## Milestone 6 — Release

Deliver:

- signed build,
- installer,
- versioned database migrations,
- release notes,
- user documentation.

---

# 86. Acceptance Criteria Summary

## Core tracking

- [ ] Global key events are captured.
- [ ] Duplicate/unwanted events are handled deterministically.
- [ ] Event processing is asynchronous.
- [ ] UI remains responsive during heavy typing.

## Persistence

- [ ] Key counts persist across application restarts.
- [ ] Daily statistics persist.
- [ ] Sessions persist.
- [ ] Data is recoverable after crash except for explicitly buffered, uncommitted events.

## Sessions

- [ ] Session begins on qualifying activity.
- [ ] Session ends after configured inactivity.
- [ ] Session metrics are deterministic.
- [ ] App switching behaves according to product rules.

## Context

- [ ] Foreground application is detected.
- [ ] Window title is captured when available.
- [ ] Document inference is clearly marked as best-effort.
- [ ] Exclusions work.

## UX

- [ ] Onboarding explains tracking.
- [ ] Tracking state is obvious.
- [ ] Pause/resume works.
- [ ] System tray works.
- [ ] Dashboard works.
- [ ] Heatmap works.
- [ ] Filtering works.

## Privacy

- [ ] Raw text is not persisted in standard mode.
- [ ] Clipboard is not collected.
- [ ] Screenshot capture is not implemented.
- [ ] Application/document collection can be disabled.
- [ ] All data can be deleted.

## Release

- [ ] Installer succeeds.
- [ ] Executable is signed.
- [ ] Startup behavior works.
- [ ] Database migration works.
- [ ] Upgrade preserves existing data.
- [ ] Uninstall behavior is documented.

---

# 87. Recommended Initial Screens

The initial product should launch with these screens:

1. Onboarding
2. Dashboard
3. Live Session
4. Keyboard Heatmap
5. Sessions
6. Session Detail
7. Applications
8. Application Detail
9. Documents
10. Productivity
11. Reports
12. Settings
13. Privacy
14. Diagnostics

---

# 88. Recommended Dashboard Layout

```text
┌────────────────────────────────────────────────────────────┐
│ KeySense                                      ● Tracking   │
├─────────────┬──────────────────────────────────────────────┤
│ Dashboard   │                                              │
│ Live        │  Keys Today   Words     Active Time   WPM   │
│ Keyboard    │  82,421       15,240    02:14:19     71    │
│ Sessions    │                                              │
│ Applications│  ┌────────────────────────────────────────┐  │
│ Documents   │  │ Typing Activity                        │  │
│ Productivity│  │                                        │  │
│ Reports     │  │                 Line Chart             │  │
│ Settings    │  │                                        │  │
│             │  └────────────────────────────────────────┘  │
│             │                                              │
│             │  ┌──────────────┐ ┌───────────────────────┐ │
│             │  │ Keyboard     │ │ Top Applications      │ │
│             │  │ Heatmap      │ │ Word      43%         │ │
│             │  │              │ │ VS Code   29%         │ │
│             │  │              │ │ Chrome    18%         │ │
│             │  └──────────────┘ └───────────────────────┘ │
│             │                                              │
│             │ Recent Sessions                              │
│             │ Word | Assignment10 | 42m | 71 WPM         │
└─────────────┴──────────────────────────────────────────────┘
```

---

# 89. Recommended Product Name

Working name:

# KeySense

Tagline candidates:

> **Know your keyboard.**

> **Measure the way you type.**

> **Your keyboard, quantified.**

> **See how you work, one keystroke at a time.**

The product should avoid branding that suggests surveillance or keylogging.

---

# 90. Final Engineering Direction

The product should be developed as a **local-first Windows analytics system with Flutter as the presentation/application framework and a narrow native Windows integration layer**.

The Windows-specific layer should remain isolated behind interfaces.

The most important technical constraint is the keyboard hook. It must be:

- stable,
- fast,
- non-blocking,
- restartable,
- testable,
- and isolated from the main Flutter UI.

The most important product constraint is privacy.

The application should not need to know what a user wrote in order to understand how they use their keyboard.

The most important design constraint is interpretability.

Every metric must answer a useful question and have a clear definition.

---

# 91. Reference Documentation

The following references were consulted for platform constraints and implementation direction.

1. Flutter Desktop Support  
   https://docs.flutter.dev/platform-integration/desktop

2. Building Windows Apps with Flutter  
   https://docs.flutter.dev/platform-integration/windows/building

3. Flutter Windows Development Setup  
   https://docs.flutter.dev/platform-integration/windows/setup

4. Flutter FFI / Native Code Binding  
   https://docs.flutter.dev/platform-integration/bind-native-code

5. Microsoft — SetWindowsHookEx  
   https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-setwindowshookexw

6. Microsoft — LowLevelKeyboardProc  
   https://learn.microsoft.com/en-us/windows/win32/winmsg/lowlevelkeyboardproc

7. Microsoft — Run and RunOnce Registry Keys  
   https://learn.microsoft.com/en-us/windows/win32/setupapi/run-and-runonce-registry-keys

---

# 92. Document Status

**Current status:** Production PRD baseline

**Next engineering artifact:** Technical Design Document (TDD)

**Next implementation milestone:** Windows keyboard-hook technical spike

**Primary risk:** Reliable, low-overhead global keyboard capture with a correct native/Dart boundary.

**Primary product risk:** User trust around keyboard monitoring.

**Primary mitigation:** Privacy-first defaults, explicit onboarding, no raw text persistence, visible tracking state, local-only architecture, and complete data deletion.
