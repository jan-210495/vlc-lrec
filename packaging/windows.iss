[Setup]
AppId=VLC-LREC-x64
AppName=VLC LREC
AppVersion=0.1.0-beta.2
DefaultDirName={code:FindVLC}
UsePreviousAppDir=no
DisableDirPage=no
DisableProgramGroupPage=yes
DisableReadyPage=yes
DisableWelcomePage=yes
DirExistsWarning=no
UninstallFilesDir={autopf}\VLC-LREC
OutputDir=..\plugin
OutputBaseFilename=vlc-lrec-windows-x64-setup
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
WizardStyle=modern
SetupLogging=yes
[Files]
Source: "..\plugin\liblrec_plugin.dll"; DestDir: "{app}\plugins\demux"; Flags: ignoreversion
Source: "..\README.ar.md"; DestDir: "{autopf}\VLC-LREC"
Source: "..\README.md"; DestDir: "{autopf}\VLC-LREC"
Source: "NOTICE.txt"; DestDir: "{autopf}\VLC-LREC"
Source: "COPYING.LGPLv2.1"; DestDir: "{autopf}\VLC-LREC"
Source: "zlib-license.txt"; DestDir: "{autopf}\VLC-LREC"
[Code]
function GetBinaryType(Path: String; var Kind: Cardinal): Boolean;
  external 'GetBinaryTypeW@kernel32.dll stdcall';
function FindVLC(Param: String): String;
begin
  if not RegQueryStringValue(HKLM64, 'Software\VideoLAN\VLC', 'InstallDir', Result) then
    Result := ExpandConstant('{autopf}\VideoLAN\VLC');
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Dir, Ver: String;
  Kind: Cardinal;
begin
  Dir := ExpandConstant('{app}');
  Result := 'Close VLC and select the installation folder of VLC 3 desktop (64-bit).';
  if not FileExists(Dir + '\libvlccore.dll') or not DirExists(Dir + '\plugins\demux') then exit;
  if not GetVersionNumbersString(Dir + '\vlc.exe', Ver) then exit;
  if Copy(Ver, 1, 2) <> '3.' then exit;
  if not GetBinaryType(Dir + '\vlc.exe', Kind) then exit;
  if Kind <> 6 then exit;
  Result := '';
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  Result := (PageID = wpSelectDir) and FileExists(WizardDirValue + '\vlc.exe')
    and DirExists(WizardDirValue + '\plugins\demux');
end;
