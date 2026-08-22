// KeySense native capture layer.
//
// Everything here runs on one dedicated thread that does nothing but pump
// messages and write 32-byte records into a lock-free ring buffer. That is the
// central design constraint of the product: a WH_KEYBOARD_LL callback runs on
// the thread that installed the hook, and if it fails to return within
// LowLevelHooksTimeout (300 ms by default) Windows silently uninstalls the
// hook with no notification at all. Hosting it on the Flutter platform thread
// would mean one long GC pause or one heavy frame permanently kills capture.
//
// Putting the keyboard hook, the foreground WinEvent hook, and the lifecycle
// window on this same thread also makes the ring buffer a true single-producer
// queue and guarantees that a foreground-change record cannot be reordered
// relative to the keystrokes around it. Attribution correctness falls out of
// the threading model rather than needing reconciliation logic.

#include "keysense_api.h"

#include <windows.h>
#include <powrprof.h>
#include <wtsapi32.h>

#include <atomic>
#include <cstring>
#include <mutex>
#include <string>
#include <vector>

namespace {

constexpr int32_t kRingCapacity = 8192;  // power of two
constexpr uint64_t kRingMask = kRingCapacity - 1;
constexpr size_t kMaxAppSlots = 512;
constexpr UINT_PTR kTimerRearm = 1;
constexpr DWORD kFlushAckTimeoutMs = 800;

// ---------------------------------------------------------------- ring buffer

KsRecord g_ring[kRingCapacity];
std::atomic<uint64_t> g_head{0};  // producer index
std::atomic<uint64_t> g_tail{0};  // consumer index
std::atomic<uint64_t> g_produced{0};
std::atomic<uint64_t> g_dropped{0};

// Single producer (the capture thread), single consumer (the Dart collector
// isolate). No locks, no allocation.
inline void RingPush(const KsRecord& r) {
  const uint64_t head = g_head.load(std::memory_order_relaxed);
  const uint64_t tail = g_tail.load(std::memory_order_acquire);
  if (head - tail >= static_cast<uint64_t>(kRingCapacity)) {
    // Drop the newest rather than overwriting the oldest, so already-observed
    // history stays intact. Reaching here means the consumer has stalled.
    g_dropped.fetch_add(1, std::memory_order_relaxed);
    return;
  }
  g_ring[head & kRingMask] = r;
  g_head.store(head + 1, std::memory_order_release);
  g_produced.fetch_add(1, std::memory_order_relaxed);
}

inline uint64_t Qpc() {
  LARGE_INTEGER li;
  QueryPerformanceCounter(&li);
  return static_cast<uint64_t>(li.QuadPart);
}

// ------------------------------------------------------------- shared state

HINSTANCE g_module = nullptr;
HANDLE g_thread = nullptr;
DWORD g_threadId = 0;
HANDLE g_readyEvent = nullptr;
HANDLE g_flushEvent = nullptr;
std::atomic<bool> g_running{false};
std::atomic<int32_t> g_startResult{0};

std::atomic<uint16_t> g_generation{1};
std::atomic<uint32_t> g_hookState{KS_HOOK_STOPPED};
std::atomic<uint32_t> g_rearmCount{0};
std::atomic<int32_t> g_rearmIntervalMs{5 * 60 * 1000};

// Default 0: until Dart confirms a tray icon exists, the close button must
// behave normally. Hiding a window with no tray icon strands the user with a
// running process they cannot reach.
std::atomic<int32_t> g_hideOnClose{0};

// Registered at window creation; the shell broadcasts it when Explorer
// restarts.
UINT g_taskbarCreatedMsg = 0;
std::atomic<uint32_t> g_lifecycleError{0};

// Two hook slots, each with its own generation stamp. See RearmHook.
HHOOK g_hooks[2] = {nullptr, nullptr};
std::atomic<uint16_t> g_slotGeneration[2] = {{1}, {0}};
int g_activeSlot = 0;

HWINEVENTHOOK g_foregroundHook = nullptr;
HWND g_lifecycleWnd = nullptr;
HPOWERNOTIFY g_powerNotify = nullptr;

std::mutex g_appMutex;
std::vector<std::wstring> g_appPaths;  // index 0 reserved for "unknown"

// ------------------------------------------------------------ record helpers

void PushSimple(uint8_t type, uint32_t a, uint32_t b) {
  KsRecord r{};
  r.ts_qpc = Qpc();
  r.type = type;
  r.generation = g_generation.load(std::memory_order_relaxed);
  r.a = a;
  r.b = b;
  RingPush(r);
}

void PushHookState(uint32_t state) {
  g_hookState.store(state, std::memory_order_relaxed);
  PushSimple(KS_REC_HOOK_STATE, state, 0);
}

// Blocks the capture thread until Dart acknowledges a durability flush, so
// counters reach disk before the machine sleeps.
void WaitForFlushAck() {
  if (!g_flushEvent) return;
  WaitForSingleObject(g_flushEvent, kFlushAckTimeoutMs);
}

// ------------------------------------------------------------- keyboard hook

LRESULT KeyboardProcImpl(int slot, int nCode, WPARAM wParam, LPARAM lParam) {
  if (nCode == HC_ACTION) {
    const KBDLLHOOKSTRUCT* k = reinterpret_cast<const KBDLLHOOKSTRUCT*>(lParam);
    KsRecord r{};
    r.ts_qpc = Qpc();
    r.type = KS_REC_KEY;
    // Stamped per hook slot, not from the shared generation: during a re-arm
    // both hooks are briefly in the chain and must be distinguishable.
    r.generation = g_slotGeneration[slot].load(std::memory_order_relaxed);

    uint8_t flags = 0;
    if (wParam == WM_KEYUP || wParam == WM_SYSKEYUP) flags |= KS_F_KEY_UP;
    if (k->flags & LLKHF_EXTENDED) flags |= KS_F_EXTENDED;
    if (k->flags & LLKHF_INJECTED) flags |= KS_F_INJECTED;
    if (k->flags & LLKHF_LOWER_IL_INJECTED) flags |= KS_F_LOWER_IL;
    r.flags = flags;

    r.a = k->vkCode;
    r.b = k->scanCode;
    RingPush(r);
  }
  // Always chain. Returning 0 without chaining happens to work but breaks
  // other hooks in the chain and is not contractual.
  return CallNextHookEx(nullptr, nCode, wParam, lParam);
}

LRESULT CALLBACK KeyboardProc0(int c, WPARAM w, LPARAM l) {
  return KeyboardProcImpl(0, c, w, l);
}
LRESULT CALLBACK KeyboardProc1(int c, WPARAM w, LPARAM l) {
  return KeyboardProcImpl(1, c, w, l);
}

HOOKPROC SlotProc(int slot) { return slot == 0 ? KeyboardProc0 : KeyboardProc1; }

// Re-arms the keyboard hook: install the replacement first, then remove the
// old one, so there is no window in which zero hooks are active and no
// keystroke can be lost.
//
// During the overlap both hooks are in the chain and the same keystroke is
// delivered twice. Windows calls the most recently installed hook first, so
// the duplicate pair arrives as (new generation, old generation) — the Dart
// side latches the highest generation seen and drops anything lower, which
// discards the duplicate deterministically. This is why each hook slot carries
// its own generation stamp rather than reading a shared counter: with a shared
// counter both copies would carry the same value and both would be counted.
void RearmHook() {
  const int next = 1 - g_activeSlot;
  const uint16_t nextGen =
      static_cast<uint16_t>(g_generation.load(std::memory_order_relaxed) + 1);

  g_slotGeneration[next].store(nextGen, std::memory_order_release);

  HHOOK fresh = SetWindowsHookExW(WH_KEYBOARD_LL, SlotProc(next), g_module, 0);
  if (!fresh) {
    // Keep the existing hook rather than leaving the app with none.
    PushHookState(KS_HOOK_ERROR);
    return;
  }

  HHOOK old = g_hooks[g_activeSlot];
  g_hooks[next] = fresh;
  g_activeSlot = next;
  g_generation.store(nextGen, std::memory_order_release);

  if (old) {
    UnhookWindowsHookEx(old);
    g_hooks[1 - next] = nullptr;
  }
  g_rearmCount.fetch_add(1, std::memory_order_relaxed);
}

// ----------------------------------------------------------- foreground hook

uint32_t InternAppPath(const std::wstring& path) {
  std::lock_guard<std::mutex> lock(g_appMutex);
  for (size_t i = 1; i < g_appPaths.size(); ++i) {
    if (_wcsicmp(g_appPaths[i].c_str(), path.c_str()) == 0) {
      return static_cast<uint32_t>(i);
    }
  }
  if (g_appPaths.size() >= kMaxAppSlots) return 0;
  g_appPaths.push_back(path);
  return static_cast<uint32_t>(g_appPaths.size() - 1);
}

void PushForegroundFor(HWND hwnd) {
  if (hwnd == nullptr) return;

  DWORD pid = 0;
  GetWindowThreadProcessId(hwnd, &pid);

  uint32_t slot = 0;  // 0 == unknown
  if (pid != 0) {
    HANDLE proc =
        OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
    if (proc) {
      wchar_t buf[1024];
      DWORD len = static_cast<DWORD>(sizeof(buf) / sizeof(buf[0]));
      if (QueryFullProcessImageNameW(proc, 0, buf, &len)) {
        slot = InternAppPath(std::wstring(buf, len));
      }
      CloseHandle(proc);
    }
  }

  // NOTE: the window title is deliberately never read. There is no
  // GetWindowTextW call anywhere in this file, and CI greps for it — the
  // product's privacy boundary is enforced mechanically, not by discipline.
  PushSimple(KS_REC_FOREGROUND, slot, pid);
}

void CALLBACK ForegroundProc(HWINEVENTHOOK, DWORD event, HWND hwnd,
                             LONG idObject, LONG idChild, DWORD, DWORD) {
  if (event != EVENT_SYSTEM_FOREGROUND) return;
  if (idObject != OBJID_WINDOW || idChild != CHILDID_SELF) return;
  PushForegroundFor(hwnd);
}

// -------------------------------------------------------- lifecycle window

LRESULT CALLBACK LifecycleWndProc(HWND hwnd, UINT msg, WPARAM w, LPARAM l) {
  // Not part of the switch: the message number is assigned at runtime by
  // RegisterWindowMessage, so it cannot be a case label.
  if (g_taskbarCreatedMsg != 0 && msg == g_taskbarCreatedMsg) {
    PushSimple(KS_REC_LIFECYCLE, KS_LC_TASKBAR_CREATED, 0);
    return 0;
  }

  switch (msg) {
    case WM_WTSSESSION_CHANGE:
      switch (w) {
        case WTS_SESSION_LOCK:
          PushSimple(KS_REC_LIFECYCLE, KS_LC_LOCK, 0);
          break;
        case WTS_SESSION_UNLOCK:
          PushSimple(KS_REC_LIFECYCLE, KS_LC_UNLOCK, 0);
          break;
        case WTS_SESSION_LOGOFF:
          PushSimple(KS_REC_LIFECYCLE, KS_LC_LOGOFF, 0);
          WaitForFlushAck();
          break;
        default:
          break;
      }
      return 0;

    case WM_POWERBROADCAST:
      if (w == PBT_APMSUSPEND) {
        if (g_flushEvent) ResetEvent(g_flushEvent);
        PushSimple(KS_REC_LIFECYCLE, KS_LC_SUSPEND, 0);
        WaitForFlushAck();
      } else if (w == PBT_APMRESUMEAUTOMATIC || w == PBT_APMRESUMESUSPEND) {
        PushSimple(KS_REC_LIFECYCLE, KS_LC_RESUME, 0);
      }
      return TRUE;

    // Message-only windows are not reliably sent WM_QUERYENDSESSION, so
    // shutdown durability is driven primarily from the Dart side at app exit.
    // This is kept as a second chance rather than as the mechanism.
    case WM_QUERYENDSESSION:
      if (g_flushEvent) ResetEvent(g_flushEvent);
      PushSimple(KS_REC_LIFECYCLE, KS_LC_SHUTDOWN, 0);
      WaitForFlushAck();
      return TRUE;

    case WM_TIMER:
      if (w == kTimerRearm) RearmHook();
      return 0;

    default:
      return DefWindowProcW(hwnd, msg, w, l);
  }
}

bool CreateLifecycleWindow() {
  static const wchar_t* kClass = L"KeySenseLifecycleWindow";
  WNDCLASSEXW wc{};
  wc.cbSize = sizeof(wc);
  wc.lpfnWndProc = LifecycleWndProc;
  wc.hInstance = g_module;
  wc.lpszClassName = kClass;
  if (RegisterClassExW(&wc) == 0) {
    const DWORD err = GetLastError();
    // ERROR_CLASS_ALREADY_EXISTS is benign; anything else is fatal here.
    if (err != ERROR_CLASS_ALREADY_EXISTS) {
      g_lifecycleError.store(err, std::memory_order_relaxed);
      return false;
    }
  }

  // A hidden top-level window rather than HWND_MESSAGE. Message-only windows
  // do not receive broadcasts, so they never see TaskbarCreated (the icon then
  // disappears for good when Explorer restarts) and are not reliably sent
  // WM_QUERYENDSESSION either. WS_EX_TOOLWINDOW keeps it out of Alt+Tab and
  // the taskbar; it is never shown.
  g_lifecycleWnd =
      CreateWindowExW(WS_EX_TOOLWINDOW, kClass, L"KeySense", WS_POPUP, 0, 0, 0,
                      0, nullptr, nullptr, g_module, nullptr);
  if (!g_lifecycleWnd) {
    g_lifecycleError.store(GetLastError(), std::memory_order_relaxed);
    return false;
  }

  // Must be registered per-process; returns the same value for every caller.
  g_taskbarCreatedMsg = RegisterWindowMessageW(L"TaskbarCreated");

  // Vista+ filters broadcasts to lower-integrity processes; allow the ones we
  // rely on through explicitly.
  if (g_taskbarCreatedMsg != 0) {
    ChangeWindowMessageFilterEx(g_lifecycleWnd, g_taskbarCreatedMsg, MSGFLT_ALLOW,
                                nullptr);
  }

  WTSRegisterSessionNotification(g_lifecycleWnd, NOTIFY_FOR_THIS_SESSION);
  PowerRegisterSuspendResumeNotification(DEVICE_NOTIFY_WINDOW_HANDLE,
                                         g_lifecycleWnd, &g_powerNotify);
  return true;
}

void Teardown() {
  if (g_hooks[0]) {
    UnhookWindowsHookEx(g_hooks[0]);
    g_hooks[0] = nullptr;
  }
  if (g_hooks[1]) {
    UnhookWindowsHookEx(g_hooks[1]);
    g_hooks[1] = nullptr;
  }
  if (g_foregroundHook) {
    UnhookWinEvent(g_foregroundHook);
    g_foregroundHook = nullptr;
  }
  if (g_lifecycleWnd) {
    KillTimer(g_lifecycleWnd, kTimerRearm);
    if (g_powerNotify) {
      PowerUnregisterSuspendResumeNotification(g_powerNotify);
      g_powerNotify = nullptr;
    }
    WTSUnRegisterSessionNotification(g_lifecycleWnd);
    DestroyWindow(g_lifecycleWnd);
    g_lifecycleWnd = nullptr;
  }
  g_hookState.store(KS_HOOK_STOPPED, std::memory_order_relaxed);
}

DWORD WINAPI CaptureThreadMain(LPVOID) {
  g_activeSlot = 0;
  g_slotGeneration[0].store(g_generation.load(std::memory_order_relaxed));

  g_hooks[0] = SetWindowsHookExW(WH_KEYBOARD_LL, KeyboardProc0, g_module, 0);
  if (!g_hooks[0]) {
    g_startResult.store(-static_cast<int32_t>(GetLastError()));
    g_hookState.store(KS_HOOK_ERROR, std::memory_order_relaxed);
    SetEvent(g_readyEvent);
    return 1;
  }

  g_foregroundHook = SetWinEventHook(
      EVENT_SYSTEM_FOREGROUND, EVENT_SYSTEM_FOREGROUND, nullptr, ForegroundProc,
      0, 0, WINEVENT_OUTOFCONTEXT | WINEVENT_SKIPOWNPROCESS);

  CreateLifecycleWindow();

  const int32_t interval = g_rearmIntervalMs.load(std::memory_order_relaxed);
  if (g_lifecycleWnd && interval > 0) {
    SetTimer(g_lifecycleWnd, kTimerRearm, static_cast<UINT>(interval), nullptr);
  }

  // EVENT_SYSTEM_FOREGROUND only fires when the foreground window *changes*,
  // so without seeding the current one the first session is attributed to
  // "Unknown" until the user happens to switch windows.
  PushForegroundFor(GetForegroundWindow());

  g_hookState.store(KS_HOOK_HEALTHY, std::memory_order_relaxed);
  g_startResult.store(0);
  g_running.store(true, std::memory_order_release);
  SetEvent(g_readyEvent);

  MSG msg;
  BOOL got;
  while ((got = GetMessageW(&msg, nullptr, 0, 0)) != 0) {
    if (got == -1) break;
    TranslateMessage(&msg);
    DispatchMessageW(&msg);
  }

  Teardown();
  g_running.store(false, std::memory_order_release);
  return 0;
}

}  // namespace

// ------------------------------------------------------------------- exports

extern "C" {

KS_EXPORT int32_t ks_start(void) {
  if (g_running.load(std::memory_order_acquire)) return 0;

  if (!g_module) {
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS |
                           GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                       reinterpret_cast<LPCWSTR>(&ks_start), &g_module);
  }
  {
    std::lock_guard<std::mutex> lock(g_appMutex);
    if (g_appPaths.empty()) g_appPaths.push_back(std::wstring());
  }

  if (!g_readyEvent) g_readyEvent = CreateEventW(nullptr, TRUE, FALSE, nullptr);
  if (!g_flushEvent) g_flushEvent = CreateEventW(nullptr, TRUE, FALSE, nullptr);
  ResetEvent(g_readyEvent);

  g_startResult.store(0);
  g_thread = CreateThread(nullptr, 0, CaptureThreadMain, nullptr, 0, &g_threadId);
  if (!g_thread) return -1;

  // Raised above normal so the hook callback is scheduled promptly even under
  // load; the thread is idle except for a 32-byte store per keystroke.
  SetThreadPriority(g_thread, THREAD_PRIORITY_ABOVE_NORMAL);

  WaitForSingleObject(g_readyEvent, 5000);
  return g_startResult.load();
}

KS_EXPORT int32_t ks_stop(void) {
  if (!g_running.load(std::memory_order_acquire)) return 0;
  if (g_threadId != 0) PostThreadMessageW(g_threadId, WM_QUIT, 0, 0);
  if (g_thread) {
    WaitForSingleObject(g_thread, 3000);
    CloseHandle(g_thread);
    g_thread = nullptr;
  }
  g_threadId = 0;
  return 0;
}

KS_EXPORT int32_t ks_drain(KsRecord* out, int32_t max_records) {
  if (!out || max_records <= 0) return 0;

  const uint64_t head = g_head.load(std::memory_order_acquire);
  uint64_t tail = g_tail.load(std::memory_order_relaxed);

  int32_t count = 0;
  while (tail < head && count < max_records) {
    out[count++] = g_ring[tail & kRingMask];
    ++tail;
  }
  g_tail.store(tail, std::memory_order_release);
  return count;
}

KS_EXPORT int32_t ks_app_path(uint32_t slot_id, uint16_t* buf, int32_t cap) {
  if (!buf || cap <= 0) return -1;
  std::lock_guard<std::mutex> lock(g_appMutex);
  if (slot_id == 0 || slot_id >= g_appPaths.size()) return -1;

  const std::wstring& path = g_appPaths[slot_id];
  const int32_t n =
      static_cast<int32_t>(path.size() < static_cast<size_t>(cap - 1)
                               ? path.size()
                               : static_cast<size_t>(cap - 1));
  std::memcpy(buf, path.c_str(), static_cast<size_t>(n) * sizeof(wchar_t));
  buf[n] = 0;
  return n;
}

KS_EXPORT uint64_t ks_qpc_frequency(void) {
  LARGE_INTEGER li;
  QueryPerformanceFrequency(&li);
  return static_cast<uint64_t>(li.QuadPart);
}

KS_EXPORT uint64_t ks_qpc_now(void) { return Qpc(); }

KS_EXPORT void ks_stats(KsNativeStats* out) {
  if (!out) return;
  out->events_produced = g_produced.load(std::memory_order_relaxed);
  out->events_dropped = g_dropped.load(std::memory_order_relaxed);
  out->generation = g_generation.load(std::memory_order_relaxed);
  out->hook_state = g_hookState.load(std::memory_order_relaxed);
  out->rearm_count = g_rearmCount.load(std::memory_order_relaxed);
  out->queue_depth = static_cast<uint32_t>(
      g_head.load(std::memory_order_relaxed) -
      g_tail.load(std::memory_order_relaxed));
  std::lock_guard<std::mutex> lock(g_appMutex);
  out->app_slot_count = static_cast<uint32_t>(g_appPaths.size());
  out->lifecycle_window_ok = g_lifecycleWnd != nullptr ? 1u : 0u;
  out->lifecycle_last_error = g_lifecycleError.load(std::memory_order_relaxed);
}

KS_EXPORT void ks_ack_flush(void) {
  if (g_flushEvent) SetEvent(g_flushEvent);
}

KS_EXPORT void ks_set_hide_on_close(int32_t enabled) {
  g_hideOnClose.store(enabled, std::memory_order_relaxed);
}

KS_EXPORT int32_t ks_should_hide_on_close(void) {
  return g_hideOnClose.load(std::memory_order_relaxed);
}

KS_EXPORT int32_t ks_set_rearm_interval(int32_t ms) {
  g_rearmIntervalMs.store(ms, std::memory_order_relaxed);
  if (g_lifecycleWnd) {
    KillTimer(g_lifecycleWnd, kTimerRearm);
    if (ms > 0) {
      SetTimer(g_lifecycleWnd, kTimerRearm, static_cast<UINT>(ms), nullptr);
    }
  }
  return 0;
}

}  // extern "C"
