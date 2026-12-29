; Inno Setup script. Build: ISCC.exe babylon.iss  ->  BabylonSetup.exe
[Setup]
AppId={{B7A1C9E2-5D34-4F6B-9C0E-2A8D71F4B610}
AppName=Babylon
AppVersion=0.0.6
DefaultDirName={autopf}\Babylon
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=babylon.ico
UninstallDisplayIcon={app}\babylon.ico
OutputDir=.
OutputBaseFilename=BabylonSetup

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "korean"; MessagesFile: "compiler:Languages\Korean.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

; old Korean-named shortcuts
[InstallDelete]
Type: files; Name: "{autodesktop}\바빌론.lnk"
Type: files; Name: "{autoprograms}\바빌론.lnk"

[Files]
Source: "scan.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "overlay.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "glossary.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "VERSION"; DestDir: "{app}"; Flags: ignoreversion
Source: "babylon.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Babylon"; Filename: "powershell.exe"; Parameters: "-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{app}\overlay.ps1"""; WorkingDir: "{app}"; IconFilename: "{app}\babylon.ico"
Name: "{autodesktop}\Babylon"; Filename: "powershell.exe"; Parameters: "-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File ""{app}\overlay.ps1"""; WorkingDir: "{app}"; IconFilename: "{app}\babylon.ico"; Tasks: desktopicon
