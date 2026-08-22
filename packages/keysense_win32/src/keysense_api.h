// KeySense native capture API.
//
// The C ABI exposed to Dart. Only ks_drain sits on a hot path, and it is a
// bounded memcpy plus one atomic store.

#ifndef KEYSENSE_API_H_
#define KEYSENSE_API_H_

#include <stdint.h>

#if defined(_WIN32)
#define KS_EXPORT __declspec(dllexport)
#else
#define KS_EXPORT
#endif

#ifdef __cplusplus
extern "C" {
#endif

// Record types.
#define KS_REC_KEY 0
#define KS_REC_FOREGROUND 1
#define KS_REC_LIFECYCLE 2
#define KS_REC_HOOK_STATE 3

// Record flags.
#define KS_F_KEY_UP 0x01
#define KS_F_EXTENDED 0x02
#define KS_F_INJECTED 0x04
#define KS_F_LOWER_IL 0x08

// Lifecycle reasons — must match Dart LifecycleReason ordinals.
#define KS_LC_LOCK 0
#define KS_LC_UNLOCK 1
#define KS_LC_SUSPEND 2
#define KS_LC_RESUME 3
#define KS_LC_LOGOFF 4
#define KS_LC_SHUTDOWN 5
// The shell recreated the taskbar (Explorer restarted). Every tray icon is
// destroyed when this happens and must be re-added, or it is gone for good.
#define KS_LC_TASKBAR_CREATED 6

// Hook states.
#define KS_HOOK_STOPPED 0
#define KS_HOOK_HEALTHY 1
#define KS_HOOK_ERROR 2

// 32 bytes, naturally aligned.
typedef struct {
  uint64_t ts_qpc;
  uint8_t type;
  uint8_t flags;
  uint16_t generation;
  uint32_t a;  // key: vkCode  | foreground: app slot | lifecycle: reason
  uint32_t b;  // key: scanCode| foreground: pid      | hook state: code
  uint32_t c;  // reserved
  uint64_t d;  // reserved
} KsRecord;

typedef struct {
  uint64_t events_produced;
  uint64_t events_dropped;
  uint32_t generation;
  uint32_t hook_state;
  uint32_t rearm_count;
  uint32_t queue_depth;
  uint32_t app_slot_count;
  // 1 when the hidden lifecycle window exists. Without it there are no
  // lock/suspend notifications and no TaskbarCreated broadcast, so a silent
  // failure here disables session closing and tray recovery.
  uint32_t lifecycle_window_ok;
  // GetLastError from the most recent lifecycle-window failure, else 0.
  uint32_t lifecycle_last_error;
} KsNativeStats;

// Starts the capture thread. Returns 0 on success, negative on failure.
KS_EXPORT int32_t ks_start(void);

// Stops the capture thread and uninstalls all hooks. Idempotent.
KS_EXPORT int32_t ks_stop(void);

// Copies up to max_records into out. Returns the number copied.
KS_EXPORT int32_t ks_drain(KsRecord* out, int32_t max_records);

// Writes the interned executable path for slot_id as UTF-16 into buf.
// Returns the character count written, or -1 if the slot is unknown.
KS_EXPORT int32_t ks_app_path(uint32_t slot_id, uint16_t* buf, int32_t cap);

KS_EXPORT uint64_t ks_qpc_frequency(void);
KS_EXPORT uint64_t ks_qpc_now(void);
KS_EXPORT void ks_stats(KsNativeStats* out);

// Releases a capture thread blocked waiting for a durability flush before
// system suspend.
KS_EXPORT void ks_ack_flush(void);

// Overrides the hook re-arm interval. Pass 0 to disable re-arming.
KS_EXPORT int32_t ks_set_rearm_interval(int32_t ms);

// Whether the window's close button should hide to the tray (1) or be allowed
// to close the app (0). Set from Dart once a tray icon is confirmed present;
// the runner reads it when handling WM_CLOSE. Defaults to 0 so a failure to
// create the tray can never leave a hidden, unreachable process.
KS_EXPORT void ks_set_hide_on_close(int32_t enabled);
KS_EXPORT int32_t ks_should_hide_on_close(void);

#ifdef __cplusplus
}
#endif

#endif  // KEYSENSE_API_H_
