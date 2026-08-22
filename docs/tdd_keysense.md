# KeySense — Technical Design Document

**Version:** 1.0
**Implements:** `prd_keysense.md` v2.0
**Status:** Approved for Milestone 1
**Scope:** MVP build

---

## 1. Summary of Technical Decisions

| Area | Decision | Driving requirement |
|---|---|---|
| Hook hosting | Dedicated native C++ thread with its own message pump; never the Flutter platform thread | FR-CAP-003 — UI jank must not kill the hook |
| Native→Dart transport | Lock-free SPSC ring buffer in shared memory, drained by Dart every 100 ms | FR-CAP-004 — callback must not allocate or block |
| Event ordering | All four native event sources on one thread → single producer, total order preserved | Correct app attribution |
| Key identity | W3C `KeyboardEvent.code`-style physical position names | Layout independence (PRD §13) |
| Clock | `QueryPerformanceCounter` for durations; anchored mapping for absolute time | PRD §10.1 — monotonic durations |
| Dart concurrency | Dedicated collector isolate owning the pipeline and the DB server | UI responsiveness under load |
| Storage | SQLite via drift, WAL, `synchronous=NORMAL`, pre-aggregated counter tables | PRD §11.5 query and durability targets |
| Encryption | SQLCipher, key sealed with DPAPI | PRD §16 |
| State/DI | Riverpod | Testability, PRD §11 fakes |

---

## 2. Component Overview

```text
┌──────────────────────── keysense_win32 (C++ FFI plugin) ─────────────────────────┐
│                                                                                  │
│   Capture thread  ── owns a message pump and all four event sources:             │
│     · WH_KEYBOARD_LL          key down / key up                                  │
│     · EVENT_SYSTEM_FOREGROUND foreground application changed                      │
│     · message-only HWND       WM_WTSSESSION_CHANGE (lock/unlock)                 │
│                               WM_POWERBROADCAST   (suspend/resume)               │
│                               WM_QUERYENDSESSION  (shutdown/logoff)              │
│                          │                                                       │
│                          ▼  single producer                                      │
│              ┌──────────────────────────┐      ┌─────────────────────┐           │
│              │ SPSC ring buffer         │      │ App path intern     │           │
│              │ 8192 × 32 B = 256 KB     │      │ table (slot → path) │           │
│              └──────────┬───────────────┘      └─────────────────────┘           │
└─────────────────────────┼────────────────────────────────────────────────────────┘
                          │  ks_drain()  every 100 ms      (FFI, no callbacks)
                          ▼
┌──────────────────────── Collector isolate (Dart) ────────────────────────────────┐
│  Normalizer → RepeatCollapser → ExclusionFilter → Sessionizer → Aggregator       │
│                                                          │                       │
│                                                          ▼  every 5 s            │
│                                                   FlushCoordinator               │
│                                                          │                       │
│                                                   drift DB server ──→ SQLite     │
│                                                          ▲    (WAL, SQLCipher)   │
└──────────────────────────────────────────────────────────┼───────────────────────┘
                    live snapshot (SendPort, 1 Hz)         │ queries (port)
                          ▼                                │
┌──────────────────────── UI isolate (Flutter + Riverpod) ─┴───────────────────────┐
│  Dashboard · Live Session · Keyboard · Sessions · Applications · Settings ·      │
│  Privacy · Diagnostics · Onboarding          Tray · Window · Autostart           │
└──────────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Project Structure

```text
keysense/
├── packages/
│   └── keysense_win32/              # FFI plugin — all C++ lives here
│       ├── src/
│       │   ├── capture_thread.cpp   # thread, pump, hook install/re-arm
│       │   ├── ring_buffer.cpp      # SPSC queue
│       │   ├── app_intern.cpp       # exe path resolution + slot table
│       │   ├── lifecycle.cpp        # message-only window, WTS/power
│       │   └── keysense_api.h       # exported C ABI
│       └── lib/keysense_win32.dart  # generated + hand-written bindings
├── lib/
│   ├── app/                         # entry, router, theme, shell
│   ├── core/                        # result, errors, logging, clock, ids
│   ├── domain/                      # entities, value objects, repo interfaces
│   ├── capture/                     # normalizer, repeat collapser, sessionizer,
│   │                                #   aggregator, flush coordinator, isolate host
│   ├── data/                        # drift schema, DAOs, migrations, crypto
│   ├── platform/                    # tray, window, autostart, single-instance
│   ├── features/                    # one folder per screen: ui + controllers
│   └── main.dart
└── test/
    ├── unit/                        # pure Dart — the bulk of the suite
    ├── integration/                 # drift + migrations + deletion
    └── windows/                     # SendInput harness, NEVER in release
```

**Rule:** nothing outside `platform/`, `data/`, and `packages/keysense_win32/` may import `dart:ffi`, `package:win32`, or drift-generated SQL. Enforced by a lint rule and a CI grep.

---

## 4. Native Layer

### 4.1 The threading decision

The low-level keyboard hook callback executes **on the thread that installed the hook**, and only while that thread pumps messages. If the callback does not return within `LowLevelHooksTimeout` (300 ms by default), **Windows removes the hook with no notification** — the app keeps running and silently stops receiving keystrokes.

Installing from the Flutter platform thread is therefore unsafe: that thread also runs the engine's frame work, and one long GC pause, one heavy build, or one blocking plugin call is enough to lose capture permanently. This is the single most important design constraint in the product.

`NativeCallable.listener` is likewise rejected as the transport: it delivers on the Dart isolate's schedule, cannot supply the hook's return value, and reintroduces dependence on Dart liveness for a callback that must never depend on it.

**Design:** a dedicated native thread whose only job is pumping messages and writing 32 bytes per event. Its callback path has no allocation, no locks, no syscalls, and no I/O — a bounded handful of microseconds regardless of what Flutter is doing.

### 4.2 Capture thread

```cpp
DWORD WINAPI CaptureThreadMain(LPVOID) {
    g_hookGeneration = 1;
    g_keyboardHook  = SetWindowsHookExW(WH_KEYBOARD_LL, LowLevelKeyboardProc, g_module, 0);
    g_foregroundHook = SetWinEventHook(EVENT_SYSTEM_FOREGROUND, EVENT_SYSTEM_FOREGROUND,
                                       nullptr, ForegroundProc, 0, 0,
                                       WINEVENT_OUTOFCONTEXT | WINEVENT_SKIPOWNPROCESS);
    CreateLifecycleWindow();               // HWND_MESSAGE; WTS + power registration
    SetTimer(g_lifecycleWnd, TIMER_REARM, REARM_INTERVAL_MS, nullptr);

    MSG msg;
    while (GetMessageW(&msg, nullptr, 0, 0) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    Teardown();
    return 0;
}
```

All four event sources — keyboard hook, WinEvent hook, WTS notifications, power notifications — are delivered to **this one thread**. That makes the ring buffer a true single-producer queue (no locks needed) and, more importantly, guarantees that a foreground-change record cannot be reordered relative to the keystrokes around it. Attribution correctness falls out of the threading model rather than requiring reconciliation logic.

### 4.3 Hook callback

```cpp
LRESULT CALLBACK LowLevelKeyboardProc(int nCode, WPARAM wParam, LPARAM lParam) {
    if (nCode == HC_ACTION) {
        const KBDLLHOOKSTRUCT* k = reinterpret_cast<KBDLLHOOKSTRUCT*>(lParam);
        Record r;
        r.tsQpc      = ReadQpc();                       // one intrinsic
        r.type       = REC_KEY;
        r.generation = g_hookGeneration;
        r.flags      = (wParam == WM_KEYUP || wParam == WM_SYSKEYUP ? F_KEY_UP : 0)
                     | (k->flags & LLKHF_EXTENDED ? F_EXTENDED : 0)
                     | (k->flags & LLKHF_INJECTED ? F_INJECTED : 0)
                     | (k->flags & LLKHF_LOWER_IL_INJECTED ? F_LOW_IL : 0);
        r.a = k->vkCode;
        r.b = k->scanCode;
        RingPush(r);                                    // two atomics, one 32-byte store
    }
    return CallNextHookEx(nullptr, nCode, wParam, lParam);
}
```

Bounded work, no allocation, always chains. `CallNextHookEx` is called unconditionally — returning 0 without chaining happens to work but breaks other hooks in the chain and is not contractual.

### 4.4 Liveness and re-arm

There is no API to ask Windows whether your hook is still installed. Absence of events is not evidence of failure, because absence of typing looks identical.

**Strategy — make the failure improbable, then insure against it anyway:**

1. The dedicated-thread design keeps callback latency three orders of magnitude below the timeout. This is the actual mitigation.
2. Every 5 minutes, on the `TIMER_REARM` tick, the hook is re-armed: **install the new hook first, then uninstall the old one.** Installing first means there is no window in which zero hooks are active, so no keystroke is lost.
3. During the overlap both hooks are briefly in the chain and may emit the same keystroke twice. Records carry a `generation`; the Dart side tracks the highest generation seen and **drops any record whose generation is lower**. A duplicate is thus discarded deterministically rather than double-counted.

   **Implementation correction (found during M1):** this only works if each hook stamps its *own* generation. Both hooks invoke the same callback, so a single shared generation counter would make both copies of a duplicated keystroke carry an identical value — and both would be counted, which is precisely the failure the scheme exists to prevent. The native layer therefore keeps **two hook slots, each with its own generation stamp** (`KeyboardProc0`/`KeyboardProc1` over a shared impl). Windows invokes the most recently installed hook first, so a duplicated pair arrives as (new generation, old generation), and the drop-lower-generation rule discards the second copy.

   Measured: with injection spanning four re-arms, 60 synthetic presses produced exactly 60 records. Note this confirms duplicates do not occur in practice — the overlap window is a few microseconds wide, so the test cannot reliably *force* a collision. The per-slot stamping is defensive against a window the test cannot open on demand.
4. `SetWindowsHookExW` returning null is a real, observable failure and is reported to Dart via the ring buffer as a `REC_HOOK_STATE` record, which drives the ERROR state and backoff retry in §8.1.

### 4.5 Foreground tracking and application interning

`ForegroundProc` runs on the capture thread. Resolving an executable path costs a process handle open and a `QueryFullProcessImageNameW` — too heavy for the keyboard callback, but foreground changes are rare (single-digit per minute), so doing it inline here is fine.

Paths are interned into a fixed table of 512 slots (case-insensitive compare, LRU eviction). The ring record carries only `slotId`. Dart calls `ks_app_path(slotId, buf, len)` once per unseen slot and caches the result, so the hot path never moves strings.

Resolution failure (protected process, race with exit) yields `slotId = 0`, reserved for `Unknown`.

Window titles are never read. `GetWindowTextW` does not appear in the codebase — this is verified by a CI grep, so PRD §7.3 is enforced mechanically rather than by discipline.

### 4.6 Lifecycle window

A `HWND_MESSAGE` window on the capture thread registers for `WTSRegisterSessionNotification` and `PowerRegisterSuspendResumeNotification`, and emits `REC_LIFECYCLE` records for: lock, unlock, suspend, resume, session logon/logoff, and `WM_QUERYENDSESSION`.

Suspend and end-session handling are **synchronous**: the native side signals Dart and waits up to 800 ms for a flush acknowledgement before returning, so counters are durable before the machine sleeps or the process is killed.

### 4.7 Ring buffer

```c
typedef struct {           // 32 bytes, cache-friendly, no padding surprises
    uint64_t tsQpc;
    uint8_t  type;         // 0 key · 1 foreground · 2 lifecycle · 3 hook state
    uint8_t  flags;
    uint16_t generation;
    uint32_t a;            // key: vkCode   | fg: slotId   | lifecycle: reason
    uint32_t b;            // key: scanCode | fg: pid      | hookState: code
    uint32_t c;            // reserved
    uint64_t d;            // reserved
} KsRecord;
```

Capacity 8192 records (256 KB). Producer and consumer indices are `std::atomic<uint64_t>` with acquire/release ordering — no locks, no allocation.

**Overflow policy:** at capacity, the new record is dropped and `droppedCount` is incremented. Dropping the newest rather than overwriting the oldest keeps already-observed history intact. At a 100 ms drain interval, filling 8192 slots requires sustained input above 80,000 keys/second; overflow in practice means the consumer isolate has stalled, which is exactly what the dropped counter should surface (PRD §11.5 target: < 0.01%).

### 4.8 Exported C ABI

```c
int32_t  ks_start(void);                                   // spawn capture thread
int32_t  ks_stop(void);
int32_t  ks_drain(KsRecord* out, int32_t maxRecords);      // returns count copied
int32_t  ks_app_path(uint32_t slotId, wchar_t* buf, int32_t cap);
uint64_t ks_qpc_frequency(void);
uint64_t ks_qpc_now(void);
void     ks_stats(KsNativeStats* out);                     // dropped, generation, hook state
void     ks_ack_flush(void);                               // releases a blocked suspend
```

Only `ks_drain` is on a hot path, and it is a bounded `memcpy` plus one atomic store.

### 4.9 Clock

Durations use QPC ticks exclusively — immune to NTP correction and DST (PRD §10.1). Absolute timestamps come from an anchor pair `(qpcAtAnchor, unixMsAtAnchor)` captured at start and **re-established on every resume-from-suspend**, since QPC behavior across sleep is not uniform across hardware. Because sessions close on suspend anyway (PRD §10.1), no session ever spans a re-anchor.

---

## 5. Capture Pipeline (Dart)

Runs entirely in the **collector isolate**. Every stage below the FFI boundary is pure Dart with injected dependencies, so the whole pipeline is unit-testable by feeding synthetic `KsRecord` lists — no Windows required.

### 5.1 Normalizer

Produces a stable `keyId` from `(vkCode, scanCode, extendedFlag)` using W3C `KeyboardEvent.code` naming: `KeyA`, `Digit1`, `Space`, `Backspace`, `ShiftLeft`, `ControlRight`, `NumpadEnter`, `ArrowUp`, `F1`, `Semicolon`.

These names describe **physical position, not produced character**, which is what makes the heatmap meaningful and makes AZERTY/QWERTZ/Colemak support a data change in Phase 2 rather than a rewrite.

Disambiguation is a pure lookup — no `MapVirtualKey`, no layout state, fully deterministic and testable:

| Ambiguous VK | Rule |
|---|---|
| `VK_SHIFT` | scanCode `0x2A` → `ShiftLeft`; `0x36` → `ShiftRight` |
| `VK_CONTROL` | extended → `ControlRight`, else `ControlLeft` |
| `VK_MENU` | extended → `AltRight`, else `AltLeft` |
| `VK_RETURN` | extended → `NumpadEnter`, else `Enter` |
| Numpad digits | distinguished by scanCode; NumLock state irrelevant |

Unmapped codes become `Unknown_0x{vk:02X}` — counted, never dropped, so nothing silently vanishes.

Classification (`characterLike`, `correction`, `modifier`, `navigation`, `function`, `system`) follows PRD §8.1 and is a table, not a chain of conditionals.

### 5.2 Repeat collapser

Implements PRD §9.2. State is a `Map<String, _KeyDownState>`.

```
on KEY_DOWN(keyId, ts):
    st = downState[keyId]
    if st == null:
        downState[keyId] = _KeyDownState(ts, repeats: 0)
        emit Press(keyId, ts)                 // the only place a press is emitted
    else:
        st.repeats++                          // auto-repeat: suppressed
        st.lastRepeatTs = ts

on KEY_UP(keyId, ts):
    st = downState.remove(keyId)
    if st != null:
        emit PressEnded(keyId, holdMs: ts - st.downTs, repeats: st.repeats)

on TICK (1 Hz):                                // defensive: key-up can be missed
    for st where ts - max(st.downTs, st.lastRepeatTs) > 30s: downState.remove(...)

on HOOK_REARM | LOCK | SUSPEND | PAUSE:
    downState.clear()                          // stale state cannot survive a discontinuity
```

Holding Backspace now contributes one press plus a hold duration, instead of ~60 presses. Modifier state for chord detection (§5.4) reads from this same map, so a held Ctrl is correctly "down" throughout without being re-counted.

### 5.3 Exclusion filter

Holds the excluded executable set. While the foreground application is excluded, key records are discarded before reaching the sessionizer — not counted globally, not counted per-app, per PRD FR-EXC-002. No segment is opened for an excluded application, and no evidence that it ran is written anywhere.

Idle timing is unaffected: no presses arrive, so the idle timer runs normally and a session in progress closes on schedule.

In **Private** mode the filter passes everything through but the sessionizer attributes all segments to `applicationId = null`, so no application is ever written to disk.

### 5.4 Chord detector

On each non-modifier press, snapshot the currently-down modifier set from §5.2 and, if non-empty, emit `chordId` in canonical order (`Ctrl+Shift+KeyS`). Counters only; no sequence, no timing.

### 5.5 Sessionizer

Owns the open session and its open segment. A 1 Hz tick drives idle detection — it cannot be event-driven, since the defining condition is the *absence* of events.

```
on Press(p):
    if session == null: session = openSession(p.ts)
    if segment == null || segment.appId != currentAppId:
        closeSegment(p.ts); segment = openSegment(currentAppId, p.ts)
    session.lastPressTs = p.ts
    activeTime.record(p.ts)                  // §5.6
    aggregator.add(p)

on ForegroundChanged(appId):                 // does NOT close the session — PRD §10.2
    closeSegment(now); segment = null        // next press opens the new one

on Tick:
    if session != null && now - session.lastPressTs >= idleTimeout:
        closeSession(reason: idle, endedAt: session.lastPressTs)
        //   ^ ends at the LAST PRESS, not at timeout expiry, so the idle
        //     window is never counted as session duration

on Lock | Suspend | Shutdown | Pause | Exit:
    closeSession(reason: ...); flush(force: true)
```

Closing at `lastPressTs` rather than `lastPressTs + idleTimeout` matters: otherwise every session is inflated by exactly the idle timeout, and the default is two minutes.

### 5.6 Active-time accumulator

Implements PRD §8.4 exactly, as a two-field accumulator requiring no history:

```dart
void record(int ts) {
  if (_lastTs == null || ts - _lastTs! > kActiveGapCeilingMs) {
    _activeMs += kBurstTailMs;                 // new burst
  } else {
    _activeMs += ts - _lastTs!;                // continue burst
  }
  _lastTs = ts;
}
```

`kActiveGapCeilingMs = 5000`, `kBurstTailMs = 1000`. One instance per open segment; session and daily totals are sums of segment values, which keeps PRD §8.7 invariants true by construction rather than by reconciliation.

### 5.7 Aggregator and flush

In-memory deltas, all additive:

```dart
Map<String,int> keyPresses, keyRepeats, keyHoldMs;   // by keyId
Map<String,int> chordCounts;
int totalPresses, characterLikePresses, correctionPresses;
```

Flushed every **5 s** (not v1.0's 1 s: at 1 s this is ~86,000 transactions/day, which keeps a laptop disk awake for no benefit), plus forced on session close, segment close, lifecycle events, pause, and exit. Maximum data loss on hard kill is one flush window — accepted by PRD §16.

Each flush is **one transaction** of additive UPSERTs:

```sql
INSERT INTO daily_key_counts (date_key, key_id, press_count) VALUES (?, ?, ?)
ON CONFLICT (date_key, key_id) DO UPDATE SET press_count = press_count + excluded.press_count;
```

Deltas clear only after commit. On failure they are retained and retried with backoff; if retained deltas exceed 200,000 entries the oldest are dropped and `DatabaseDegraded` is raised to Diagnostics (PRD §11.5 / §8.2 below).

Because every write is `x = x + delta` and deltas are cleared only on commit, a partially applied flush is impossible (single transaction) and a retried flush is not double-applied.

---

## 6. Persistence

### 6.1 Configuration

```sql
PRAGMA journal_mode = WAL;         -- concurrent readers during writes
PRAGMA synchronous  = NORMAL;      -- WAL-safe; full fsync per commit is unnecessary
PRAGMA foreign_keys = ON;
PRAGMA busy_timeout = 5000;
```

### 6.2 Schema v1

```sql
CREATE TABLE schema_version (
    version    INTEGER NOT NULL,
    applied_at INTEGER NOT NULL
);

CREATE TABLE applications (
    id              INTEGER PRIMARY KEY,
    executable_path TEXT    NOT NULL COLLATE NOCASE UNIQUE,
    process_name    TEXT    NOT NULL,
    display_name    TEXT    NOT NULL,
    is_excluded     INTEGER NOT NULL DEFAULT 0,
    first_seen_at   INTEGER NOT NULL,
    last_seen_at    INTEGER NOT NULL
);

CREATE TABLE sessions (
    id                     INTEGER PRIMARY KEY,
    started_at             INTEGER NOT NULL,   -- UTC ms
    ended_at               INTEGER,
    date_key               TEXT    NOT NULL,   -- local YYYY-MM-DD of start
    wall_clock_ms          INTEGER NOT NULL DEFAULT 0,
    active_typing_ms       INTEGER NOT NULL DEFAULT 0,
    total_presses          INTEGER NOT NULL DEFAULT 0,
    character_like_presses INTEGER NOT NULL DEFAULT 0,
    correction_presses     INTEGER NOT NULL DEFAULT 0,
    close_reason           TEXT                -- idle|lock|suspend|shutdown|pause|exit|crash
);

-- The fix for v1.0's contradiction: sessions span applications, segments don't.
CREATE TABLE session_segments (
    id                     INTEGER PRIMARY KEY,
    session_id             INTEGER NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    application_id         INTEGER REFERENCES applications(id) ON DELETE CASCADE,
    started_at             INTEGER NOT NULL,
    ended_at               INTEGER,
    date_key               TEXT    NOT NULL,
    active_typing_ms       INTEGER NOT NULL DEFAULT 0,
    total_presses          INTEGER NOT NULL DEFAULT 0,
    character_like_presses INTEGER NOT NULL DEFAULT 0,
    correction_presses     INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE segment_key_counts (
    segment_id    INTEGER NOT NULL REFERENCES session_segments(id) ON DELETE CASCADE,
    key_id        TEXT    NOT NULL,
    press_count   INTEGER NOT NULL DEFAULT 0,
    repeat_count  INTEGER NOT NULL DEFAULT 0,
    hold_ms_total INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (segment_id, key_id)
) WITHOUT ROWID;

CREATE TABLE daily_key_counts (
    date_key    TEXT    NOT NULL,
    key_id      TEXT    NOT NULL,
    press_count INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (date_key, key_id)
) WITHOUT ROWID;

CREATE TABLE lifetime_key_counts (             -- denormalized; same transaction as daily
    key_id      TEXT PRIMARY KEY,
    press_count INTEGER NOT NULL DEFAULT 0
) WITHOUT ROWID;

CREATE TABLE daily_stats (
    date_key               TEXT PRIMARY KEY,
    total_presses          INTEGER NOT NULL DEFAULT 0,
    character_like_presses INTEGER NOT NULL DEFAULT 0,
    correction_presses     INTEGER NOT NULL DEFAULT 0,
    active_typing_ms       INTEGER NOT NULL DEFAULT 0,
    sessions_count         INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE app_daily_stats (
    date_key               TEXT    NOT NULL,
    application_id         INTEGER NOT NULL REFERENCES applications(id) ON DELETE CASCADE,
    total_presses          INTEGER NOT NULL DEFAULT 0,
    character_like_presses INTEGER NOT NULL DEFAULT 0,
    correction_presses     INTEGER NOT NULL DEFAULT 0,
    active_typing_ms       INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (date_key, application_id)
) WITHOUT ROWID;

CREATE TABLE hourly_stats (                    -- powers the activity chart
    date_key      TEXT    NOT NULL,
    hour          INTEGER NOT NULL,            -- 0–23 local
    total_presses INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (date_key, hour)
) WITHOUT ROWID;

CREATE TABLE chord_daily_counts (
    date_key TEXT    NOT NULL,
    chord_id TEXT    NOT NULL,                 -- e.g. 'Ctrl+KeyC'
    count    INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (date_key, chord_id)
) WITHOUT ROWID;

CREATE TABLE settings (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE INDEX idx_sessions_started   ON sessions (started_at DESC);
CREATE INDEX idx_sessions_date      ON sessions (date_key);
CREATE INDEX idx_segments_session   ON session_segments (session_id);
CREATE INDEX idx_segments_app_date  ON session_segments (application_id, date_key);
```

**Notes.**
`lifetime_key_counts` is a deliberate denormalization: the lifetime heatmap is the product's signature view and must not scan years of `daily_key_counts`. It is written in the same transaction as the daily rows, so the two can never diverge; an invariant test asserts equality.

**The application is the finest attribution grain that exists.** A segment names an application and nothing more — there is no document, window, or title dimension, and no placeholder column reserved for one (PRD NG8). Per-application totals such as *"Microsoft Word — 42,871 keys"* are the intended answer, not a coarsened one.

Keeping a reserved column would buy nothing anyway: SQLite's `ALTER TABLE ... ADD COLUMN` is a non-destructive, O(1) metadata change, so a future dimension — if the product ever reversed this decision — remains a one-line additive migration. The column is omitted because it should not exist, not because it would be hard to add.

There is no raw event table. There is nowhere to store one. That is the point.

### 6.3 Migrations

Drift's `MigrationStrategy`, forward-only, non-destructive. `schema_version` is authoritative. CI asserts that every shipped schema version migrates cleanly to head using drift's schema snapshots, and each migration ships with a fixture database from the prior release. Downgrade is refused with a clear message rather than attempted.

### 6.4 Encryption at rest

SQLCipher via `sqlcipher_flutter_libs`. A 32-byte key is generated from `BCryptGenRandom` on first run, sealed with DPAPI `CryptProtectData` (`CRYPTPROTECT_UI_FORBIDDEN`, user scope), and written to `%APPDATA%\KeySense\db.key`.

**Honest limit, per PRD §7.4, and stated in the Privacy screen:** DPAPI ties the key to the Windows user account. This protects the database from other users of the machine and from someone copying the file to another machine. It does **not** protect against software running as the same user — such software can unseal the key exactly as KeySense does. Claiming otherwise would be false.

*Contingency:* if SQLCipher destabilizes the Windows build during M1–M2, the fallback is to ship unencrypted **with the Privacy screen and onboarding amended to say so plainly**. The fallback is a disclosure change, never a silent one.

### 6.5 Deletion

"Delete all data" runs in one transaction: delete from every table, `VACUUM`, then delete the WAL, the shared-memory file, the key file, and any generated share cards. Post-deletion, an integrity assertion confirms every table is empty; the result is reported to the user rather than assumed. Per-day and per-application deletion cascade through the foreign keys above.

---

## 7. Presentation Layer

### 7.1 Isolates and data flow

The collector isolate hosts the drift database server. The UI isolate connects as a client over a port. There is exactly one SQLite connection, owned by the writer, so reader/writer contention is structurally impossible.

Two data paths reach the UI:

- **Persisted analytics** — drift streams. Dashboards react to flushes automatically.
- **Live state** — a `LiveSnapshot` (session elapsed, presses, est. WPM, correction ratio, current app, tracking state) pushed over a `SendPort` at 1 Hz. It never touches the database, which is why the Live Session screen stays smooth and why unflushed activity is still visible.

### 7.2 State management

Riverpod. Repositories are exposed as providers over the domain interfaces (`KeyboardMonitor`, `ForegroundTracker`, `SessionRepository`, `StatisticsRepository`, `SettingsRepository`, `StartupService`, `TrayService`), each with a Windows implementation and a fake. View state is immutable; no SQL and no FFI above the data layer.

### 7.3 Query strategy

Every dashboard read hits a pre-aggregated table with a covering primary key — no scans of `segment_key_counts` for range queries. Target p95 < 100 ms at two years of data (PRD §11.5), verified by a seeded-database benchmark in CI rather than by inspection.

### 7.4 Keyboard heatmap

The layout is **data**, not a widget tree: rows of `{keyId, x, y, w, h}` in units of key-widths, loaded from an asset. The renderer is a single `CustomPainter` that maps `count / maxVisibleCount` to a color ramp.

This is what makes PRD §13's international-layout obligation cheap: a new layout is a new asset file. It also means the required table view (PRD §16 accessibility) renders from the same source data, so the two views cannot disagree.

Intensity uses a perceptually uniform ramp with a **discrete, labeled legend** — color is never the only encoding; each key also shows its count on hover and in the table view.

### 7.5 Platform services

Tray via `tray_manager`, window behavior via `window_manager`. Autostart is a direct write to `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` through `package:win32` rather than a third-party plugin — one less native binary in a product with an antivirus-reputation problem (PRD §15.1).

Single-instance via a named mutex (`Local\KeySense.SingleInstance`); a second launch signals the first to show its window, then exits.

### 7.6 Share card

Composed offscreen in a `RepaintBoundary`, rendered at 2× via `toImage`, encoded to PNG, saved to a user-chosen path. Purely local; there is no upload path in the codebase.

---

## 8. Failure Handling

### 8.1 Hook failure

`ks_start` failure or a `REC_HOOK_STATE` error record → retry with exponential backoff (1 s, 2 s, 4 s … capped at 60 s). Tracking state becomes `ERROR`, which is visible in the tray icon, on the dashboard, and in Diagnostics, with a Retry action. Statistics already persisted are untouched. The app never silently appears to be tracking when it is not — that failure mode would poison trust faster than a crash.

### 8.2 Database failure

Deltas are retained in the bounded buffer (§5.7) and retried with backoff. Beyond the cap, oldest deltas are dropped and `DatabaseDegraded` surfaces in Diagnostics with a dropped count. The UI stays responsive throughout; capture never stops because persistence is unhappy.

### 8.3 Corruption

Stop writes → copy the file to `db.corrupt.<timestamp>` → `PRAGMA integrity_check` → attempt recovery → if recovery fails, start a fresh database and keep the corrupt copy for the user to retrieve. The user is told what happened and where the old file is. Never silently discarded.

### 8.4 Unclean shutdown

On start, any session with `ended_at IS NULL` is closed with `close_reason = 'crash'` and `ended_at` set to its last known activity. WAL replay handles the rest. Loss is bounded by the flush window.

---

## 9. Testing

### 9.1 Unit — the bulk of the suite, pure Dart, no Windows

The entire pipeline below the FFI boundary consumes `List<KsRecord>`, so every scenario is expressible as a fixture. Covered: normalization including all §5.1 disambiguation rules; repeat collapsing including missed key-up recovery; chord detection; exclusion behavior; sessionization for **every** close trigger in PRD §10.1; active-time accumulation against hand-computed expectations; WPM including the 30 s suppression rule; correction ratio; aggregation rollups; all PRD §8.7 invariants as property tests over generated event streams.

### 9.2 Integration

Migration from every shipped schema version using fixture databases; crash recovery via process kill mid-flush; encryption key provisioning; deletion completeness (asserted by row counts, not by trust); dashboard benchmark against a seeded two-year database.

### 9.3 Windows integration

Hook install / re-arm / duplicate suppression across generations; foreground change attribution; left/right modifier distinction; lock, suspend, and resume session closure; tray; single-instance; autostart registry round-trip.

### 9.4 Injection harness — and the release guard

Automated capture testing needs synthetic input via `SendInput`, which PRD NG4 forbids in the product and FR-CAP-006 filters out by default.

The harness lives in `test/windows/` and is never referenced from `lib/`. The injected-event filter is overridable only when a compile-time flag is set. **A release-build CI check greps the shipped binary and the dependency tree for `SendInput` and fails the build if present.** The exemption is enforced, not merely documented.

### 9.5 Soak

Milestone 1 gate per PRD §11.6: 72 hours continuous, zero silent unhooks, counts verified against a scripted input sequence, no perceptible typing latency in a blind test, memory flat across the run.

---

## 10. Build, Packaging, Distribution

**Dependencies**, kept deliberately small — every third-party native binary is additional antivirus surface (PRD §15.1): `drift` + `sqlcipher_flutter_libs`, `flutter_riverpod`, `win32`, `ffi`, `tray_manager`, `window_manager`, `path_provider`, `fl_chart` (pure Dart). Native code beyond these is confined to `packages/keysense_win32`.

**Signing.** Every build from the first alpha is signed, including internal ones. SmartScreen reputation accumulates against a signing identity over time and volume; starting at release means shipping into a warning dialog for months. The certificate is a prerequisite for M1, not M6.

**Installer.** MSIX is unavailable — the Store sandbox forbids global hooks (PRD §15.1) — so an Inno Setup or WiX installer producing a signed EXE is the path. Per-user install, no elevation. No packers, no obfuscation, no anti-debugging: all three raise heuristic malware scores in a product already shaped like a keylogger.

**Uninstall.** Prompts for whether to delete collected data; removes the `Run` registry value unconditionally.

**Antivirus.** Every release is scanned before publication and proactively submitted to Microsoft's false-positive portal. Installer checksums are published alongside downloads.

---

## 11. Open Items

| # | Item | Owner | Needed by |
|---|---|---|---|
| T1 | SQLCipher stability on the Windows build; confirm or invoke the §6.4 fallback | Eng | M2 |
| T2 | Signing certificate procurement — blocked on the licensing decision (PRD §15.4) | Product | M1 |
| T3 | Flutter Windows screen-reader spike before any accessibility claim (PRD §15.5) | Eng | M5 |
| T4 | Open-source decision for the capture and storage layers (PRD §15.2) | Product | Before public posting |
| T5 | Confirm re-arm interval empirically during the M1 soak; 5 min is an estimate | Eng | M1 |
