# KeySense — signing and publishing to the Microsoft Store

Practical guide for getting KeySense from `KeySense-1.0.0-setup.exe` to a Store
listing.

The headline: **Store distribution signs the app for you.** Microsoft signs
every Store package, so the code-signing certificate problem — and the
SmartScreen warning that comes with an unsigned download — disappears. That is
the single biggest reason to go this route.

---

## 1. What changes, and what doesn't

| | Direct download (today) | Microsoft Store |
|---|---|---|
| Format | Inno Setup `.exe` | MSIX package |
| Signing | Your own certificate (~$200–400/yr, or EV) | **Microsoft signs it** |
| SmartScreen | Warns until reputation builds | No warning |
| Updates | Manual | Automatic |
| Keyboard hook | Works | Works — see §3 |
| Autostart | `Run` registry key | **Must change** — see §4 |
| Cost | Certificate | One-off developer account fee |

Keep the Inno installer. It stays useful for beta testers, and as a fallback if
certification goes badly.

**Full trust, not sandboxed.** A Flutter Windows app ships as a *packaged
full-trust Win32 app* (`runFullTrust`), not a UWP app. It is not in the
AppContainer sandbox, so `SetWindowsHookEx` works normally. This is the single
most common misconception about Store distribution and it would otherwise be a
blocker.

---

## 2. Prerequisites

**Partner Center account** — https://partner.microsoft.com/dashboard
A one-time registration fee applies (individual accounts are cheaper than
company ones; check the current figure at signup, it has changed over time).
Company accounts require identity verification that can take several days —
start this early, it is the longest lead time in the process.

**A privacy policy at a public URL.** Mandatory for this app. It monitors
keyboard input, so certification will look for one. It can be a GitHub Pages
page. Content should mirror the app's Privacy screen: what is counted, what is
never collected, that nothing leaves the device.

**Windows SDK** for `makeappx`/`signtool` — already present if Visual Studio is
installed.

---

## 3. Reserve the name and collect your identity values

In Partner Center: **Apps and games → New product → MSIX or PWA app**, then
reserve the name `KeySense`.

Once reserved, open **Product identity** and copy these three values:

```
Package/Identity/Name          e.g. 12345YourPublisher.KeySense
Package/Identity/Publisher     e.g. CN=A1B2C3D4-....
Package/Properties/PublisherDisplayName   e.g. Your Name
```

These must match exactly or the upload is rejected. Reserve the name before
building anything — the identity values do not exist until you do.

---

## 4. Code changes required before packaging

Three things in the app must change for MSIX. Two are mandatory.

### 4.1 Autostart — mandatory

MSIX **virtualises the registry**. The current `RegistryStartupService` writes to
`HKCU\...\Run` and that write silently goes nowhere in a packaged app. The
setting would appear to work and do nothing.

Packaged apps use the `windows.startupTask` manifest extension instead. Add to
the manifest's `<Application>` element:

```xml
<Extensions>
  <uap5:Extension
      Category="windows.startupTask"
      Executable="keysense.exe"
      EntryPoint="Windows.FullTrustApplication">
    <uap5:StartupTask
        TaskId="KeySenseStartup"
        Enabled="false"
        DisplayName="KeySense" />
  </uap5:Extension>
</Extensions>
```

Then implement a second `StartupService` that toggles it through
`StartupTask.GetAsync("KeySenseStartup")` / `RequestEnableAsync()`.

The interface already exists for exactly this reason — `StartupService` in
[startup_service.dart](../lib/platform/startup_service.dart) has one
implementation today and needs a `PackagedStartupService` alongside it. Detect
packaging at runtime with `GetCurrentPackageFullName()` and pick the right one.

Note the user can also disable startup from Task Manager, and the API reports
that state. Read it rather than assuming your own setting is authoritative.

### 4.2 Verify the data directory — mandatory to test

Packaged apps may have `%APPDATA%` writes redirected into the package's own
storage. The app writes its database and both logs there.

Test this explicitly after packaging: install the MSIX, run it, and confirm the
path logged on the first line of `keysense.log` is somewhere writable and that
statistics survive a restart. Do not assume it matches the unpackaged path.

If it differs, the migration helper in
[providers.dart](../lib/app/providers.dart) needs another legacy candidate so
existing users' data follows them across.

### 4.3 Drop the bundled VC++ runtime — optional

MSIX can declare a framework dependency on the VC++ runtime instead of shipping
the DLLs. Either approach works. Bundling is simpler and already proven, so
there is no reason to change it unless package size matters.

---

## 5. Build the MSIX

Add the packaging tool:

```bash
flutter pub add --dev msix
```

Add to `pubspec.yaml`:

```yaml
msix_config:
  display_name: KeySense
  publisher_display_name: Your Name
  identity_name: 12345YourPublisher.KeySense
  publisher: CN=A1B2C3D4-....
  msix_version: 1.0.0.0
  logo_path: assets/icons/keysense_mark.png
  capabilities: runFullTrust
  store: true
```

`msix_version` must be four parts and the **last must be 0** — the Store
reserves it. Increment the third part for each submission.

Build:

```bash
flutter build windows --release
dart run msix:create --store
```

Output lands in `build/windows/x64/runner/Release/keysense.msix`.

---

## 6. Test the package locally before submitting

Do not let certification be the first thing that runs your MSIX.

```bash
# Self-signed cert, for local testing only
dart run msix:create
```

Without `--store`, the tool signs with a test certificate. Install the generated
cert into **Local Machine → Trusted People**, then double-click the MSIX.

Verify, in this order — these are the things most likely to break under
packaging:

1. App launches
2. **The keyboard hook actually captures** — type, check the dashboard
3. Tray icon appears; close to tray; reopen from tray
4. Autostart toggle works *and survives a reboot*
5. Statistics persist across a restart
6. `keysense.log` shows a sensible data path

Item 2 is the one that would end the whole plan. Confirm it early.

---

## 7. Submit

In Partner Center, create a submission and provide:

**Packages** — upload the `.msix`.

**Restricted capability justification.** `runFullTrust` requires a written
justification. Say plainly what it is for:

> KeySense installs a low-level Windows keyboard hook (`SetWindowsHookEx` with
> `WH_KEYBOARD_LL`) to count keystrokes for personal typing analytics. It records
> only aggregate counters — how many times each key was pressed — and never
> records typed text, key sequences, window titles, or clipboard contents. All
> data stays on the device; the application contains no network code.

**Privacy policy URL** — required.

**Age rating questionnaire.** Answer honestly that the app collects usage data
stored locally.

**Description.** Lead with the privacy model, not the features. It is the
differentiator and it pre-empts the reviewer's main concern.

**Notes for certification.** Use this field. Tell the tester how to see it
working: install, complete onboarding, enable tracking, type for a minute, open
the dashboard. A reviewer who cannot see the app do anything is a reviewer who
fails it.

---

## 8. Certification risk — read this before you spend the money

This is the part worth going in with open eyes.

A keyboard-monitoring app is in a category reviewers scrutinise. Store policies
cover apps that collect personal information and apps that capture input. There
is a real chance of rejection or of a request for more information.

**What is in your favour**, and should be stated explicitly in the submission:

- No text is captured — it is architecturally impossible, not just policy
- No network code at all
- Explicit opt-in before any collection
- Always-visible tracking state
- Complete data deletion available in the app
- No hidden or stealth mode

**What to avoid:** any description that sounds like monitoring *other people*.
This is a self-quantification tool. Words like "monitor", "surveillance",
"employee", or "track users" in the listing will attract exactly the wrong
reading.

**If rejected**, you get a specific policy reference. Most rejections in this
category are about disclosure rather than the capability itself, and are fixable
by amending the listing and the privacy policy.

**De-risk it cheaply:** submit early with a minimal build, before you have
invested in marketing around a Store launch. A rejection is much cheaper to
discover now than after a public announcement.

---

## 9. Updates

Once listed, updates are straightforward:

1. Bump `version:` in `pubspec.yaml` and `msix_version`
2. Rebuild and `dart run msix:create --store`
3. New submission in Partner Center
4. Store pushes it to users automatically

This is why the app has no update checker. Store auto-update covers the real
case, and adding a version check would mean adding network code — which would
cost the "no network code present" claim on the Privacy screen. That trade is
not worth it.

The one version check the app does have is local: the database refuses to open
if it was written by a newer schema, rather than risking data loss.

---

## 10. If you also want direct downloads

The Inno installer stays valid. To remove the SmartScreen warning there you need
your own certificate:

- **Standard OV certificate** — cheaper, but reputation builds over time and
  users see warnings until it does
- **EV certificate** — immediate SmartScreen reputation, more expensive, requires
  a hardware token

Sign every build from the first one you share. Reputation accrues against the
signing identity over time and volume; starting late means shipping into a
warning for months.

Publish the SHA-256 next to the download either way — the build script already
prints it.

---

## Checklist

```
[ ] Partner Center account registered and verified
[ ] App name "KeySense" reserved
[ ] Identity values copied from Product identity
[ ] Privacy policy published at a public URL
[ ] PackagedStartupService implemented (startupTask)
[ ] Packaging detection wired into startupServiceProvider
[ ] msix_config added to pubspec.yaml
[ ] Local sideload test passed — especially keyboard capture
[ ] Autostart verified across a reboot
[ ] Data path verified under packaging
[ ] runFullTrust justification written
[ ] Certification notes explain how to see it working
[ ] Submitted
```

The two items that can stop everything are **keyboard capture under MSIX**
(§6.2) and **certification policy** (§8). Both are cheap to test early and
expensive to discover late.
