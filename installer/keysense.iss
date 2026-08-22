; KeySense installer — Inno Setup 6
;
; Per-user install by design: KeySense needs no administrator privilege to run
; (PRD SEC-006), and requiring elevation to install a keyboard-monitoring app
; is exactly the wrong signal to send the audience this product has to win.
;
; Build:
;   iscc installer\keysense.iss
; or:
;   powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1

#define AppName        "KeySense"
#define AppPublisher   "KeySense"
#define AppExe         "keysense.exe"
#define AppUrl         "https://github.com/"
#ifndef AppVersion
  #define AppVersion   "1.0.0"
#endif

; Stable across releases — this is what lets an upgrade replace the previous
; install instead of stacking a second copy. Never change it.
#define AppId "{{9F2B7C41-5E6A-4D18-B3C9-1A7E2F60D845}"

[Setup]
AppId={#AppId}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL={#AppUrl}
VersionInfoVersion={#AppVersion}

; lowest => installs for the current user, no UAC prompt, no admin rights.
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog

DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
DisableDirPage=auto
AllowNoIcons=yes

OutputDir=..\build\installer
OutputBaseFilename=KeySense-{#AppVersion}-setup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}

Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

; Windows 10 1809 or later.
MinVersion=10.0.17763

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; \
  GroupDescription: "Shortcuts"; Flags: unchecked

[Files]
; The entire release output. `data` carries the Flutter assets, including the
; tray icons, which the app resolves relative to this executable.
Source: "..\build\windows\x64\runner\Release\{#AppExe}"; DestDir: "{app}"; \
  Flags: ignoreversion
Source: "..\build\windows\x64\runner\Release\*.dll"; DestDir: "{app}"; \
  Flags: ignoreversion
Source: "..\build\windows\x64\runner\Release\data\*"; DestDir: "{app}\data"; \
  Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\Uninstall {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; \
  Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; \
  Description: "Start {#AppName}"; \
  Flags: nowait postinstall skipifsilent

[UninstallRun]
; KeySense holds a keyboard hook and a single-instance mutex; it must be gone
; before its files are removed or the uninstall leaves locked DLLs behind.
Filename: "{cmd}"; Parameters: "/C taskkill /F /IM {#AppExe}"; \
  Flags: runhidden; RunOnceId: "StopKeySense"

[Registry]
; The app writes this itself when autostart is enabled in Settings; removing it
; here guarantees an uninstall cannot leave a startup entry pointing at a
; deleted executable.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; \
  ValueName: "KeySense"; ValueType: none; Flags: deletevalue uninsdeletevalue

[Code]
{ Statistics live outside the install directory, so uninstalling does not
  remove them by default. Ask — deleting someone's data silently is worse than
  leaving a folder behind, and keeping it means a reinstall picks up where they
  left off. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir: String;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    DataDir := ExpandConstant('{userappdata}\KeySense');
    if DirExists(DataDir) then
    begin
      if MsgBox('Also delete your KeySense statistics?' + #13#10 + #13#10 +
                'This removes every key count, session, and application record '
                + 'stored on this PC. Choose No to keep them for a future '
                + 'reinstall.' + #13#10 + #13#10 + DataDir,
                mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
        DelTree(DataDir, True, True, True);
    end;
  end;
end;
