#include "flutter_window.h"

#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cwchar>
#include <string>

#include <optional>

#include "flutter/generated_plugin_registrant.h"

namespace {

// Appends a line to the runner log.
//
// Written from native code, synchronously, because the failure being chased
// here kills the process: anything queued through Dart never reaches disk. This
// is the only way to see which window message actually arrives and what the
// runner decided to do with it.
void RunnerLog(const char* fmt, ...) {
  wchar_t appdata[MAX_PATH];
  if (GetEnvironmentVariableW(L"APPDATA", appdata, MAX_PATH) == 0) return;

  std::wstring path(appdata);
  path += LR"(\KeySense\KeySense\runner.log)";

  FILE* f = nullptr;
  if (_wfopen_s(&f, path.c_str(), L"a") != 0 || f == nullptr) return;

  SYSTEMTIME t;
  GetLocalTime(&t);
  fprintf(f, "%02d:%02d:%02d.%03d  ", t.wHour, t.wMinute, t.wSecond,
          t.wMilliseconds);

  va_list args;
  va_start(args, fmt);
  vfprintf(f, fmt, args);
  va_end(args);

  fputc('\n', f);
  fclose(f);
}

// True when Windows launched the app from the sign-in entry.
//
// The startup entry appends this flag so a login launch lands in the tray
// instead of throwing a window in front of whatever the user was doing.
// Suppressing the initial Show() here is the only reliable place: the Dart side
// can ask for the window to be hidden, but the runner shows it on the first
// frame afterwards and the window reappears.
bool LaunchedAtStartup() {
  static const bool value = []() {
    const wchar_t* line = GetCommandLineW();
    return line != nullptr && wcsstr(line, L"--startup") != nullptr;
  }();
  return value;
}

// Reads the hide-on-close flag from the capture plugin.
//
// The plugin is an FFI library loaded by Dart rather than by the plugin
// registrant, so the module may legitimately not be present yet. Defaults to
// "do not hide" whenever the flag cannot be read — the safe direction, since
// hiding without a tray icon strands the user.
bool ShouldHideOnClose() {
  HMODULE module = GetModuleHandleW(L"keysense_win32.dll");
  if (!module) {
    RunnerLog("hide-on-close: plugin module not loaded -> false");
    return false;
  }
  using ShouldHideFn = int32_t (*)();
  auto fn = reinterpret_cast<ShouldHideFn>(
      GetProcAddress(module, "ks_should_hide_on_close"));
  if (!fn) {
    RunnerLog("hide-on-close: export missing -> false");
    return false;
  }
  const bool value = fn() != 0;
  RunnerLog("hide-on-close: %s", value ? "true" : "false");
  return value;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    if (!LaunchedAtStartup()) {
      this->Show();
    }
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  // KeySense runs in the tray: the close button hides the window and capture
  // keeps going. Quitting happens through the tray's Exit item, which calls
  // DestroyWindow directly and so arrives as WM_DESTROY, not WM_CLOSE.
  //
  // This must be handled before HandleTopLevelWindowProc. Flutter's Windows
  // lifecycle manager turns WM_CLOSE into an app-exit request, and letting it
  // do so terminated the process — stopping the keyboard hook, which is the
  // one thing a background tracker must never do on a window close.
  //
  // Hiding is conditional. The Dart side sets this flag only once a tray icon
  // is confirmed present; if the tray failed, closing must genuinely close,
  // because a hidden window with no tray icon is a running process the user
  // has no way to reach.
  // Both messages must be caught. Clicking the X, pressing Alt+F4, or choosing
  // Close from the system menu all send WM_SYSCOMMAND/SC_CLOSE; only
  // DefWindowProc turns that into WM_CLOSE, and by then window_manager's
  // window-proc subclass and Flutter's lifecycle manager have already had it.
  // Handling WM_CLOSE alone looked correct under a synthetic PostMessage test
  // and did nothing for a real button press.
  const bool is_close_request =
      message == WM_CLOSE ||
      (message == WM_SYSCOMMAND && (wparam & 0xFFF0) == SC_CLOSE);

  if (message == WM_CLOSE) RunnerLog("WM_CLOSE received");
  if (message == WM_SYSCOMMAND) {
    RunnerLog("WM_SYSCOMMAND wparam=0x%04X (SC_CLOSE=0x%04X)",
              (unsigned)(wparam & 0xFFF0), (unsigned)SC_CLOSE);
  }
  if (message == WM_DESTROY) RunnerLog("WM_DESTROY — window is going away");

  if (is_close_request && ShouldHideOnClose()) {
    RunnerLog("hiding to tray");
    ShowWindow(hwnd, SW_HIDE);
    return 0;
  }

  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
