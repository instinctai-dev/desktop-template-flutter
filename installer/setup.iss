#define AppName "Business Desk"
#define AppVersion GetEnv("APP_VERSION")
[Setup]
AppId={{6C1D7B1A-8E0F-4B52-9C55-1D2F5A7E9B10}
AppName={#AppName}
AppVersion={#AppVersion}
DefaultDirName={autopf}\BusinessDesk
DefaultGroupName={#AppName}
OutputDir=..\dist
OutputBaseFilename=BusinessDesk-Setup
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion
[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\desktop_template.exe"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\desktop_template.exe"
[Run]
Filename: "{app}\desktop_template.exe"; Description: "Launch"; Flags: nowait postinstall skipifsilent
