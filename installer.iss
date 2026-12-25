[Setup]
AppId=senchsus.SenchKava
AppName=SenchKava
AppVersion=1.1.0-beta.3
UsePreviousAppDir=yes
CloseApplications=yes
RestartApplications=no
DefaultDirName={localappdata}\Programs\SenchKava
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
SetupIconFile=Kava.ico
UninstallDisplayIcon={app}\Kava.exe
OutputBaseFilename=SenchKava-Setup
OutputDir=release
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
[Languages]
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
[Files]
Source: "dist\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{userprograms}\SenchKava"; Filename: "{app}\Kava.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\SenchKava"; Filename: "{app}\Kava.exe"; WorkingDir: "{app}"
[Run]
Filename: "{app}\Kava.exe"; Description: "Запустить SenchKava"; Flags: nowait postinstall skipifsilent




