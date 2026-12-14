; Inno Setup script – build with: iscc packaging\kova.iss  (after PyInstaller)
#define AppName "Kova"
#ifndef AppVersion
  #define AppVersion "0.2.0"
#endif

[Setup]
AppId={{6F2C7A1E-4B7D-4E3A-9C55-2B1D0E8A7A0BA}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Kova
AppComments=Helyi agent harness helyi LLM-ekhez
DefaultDirName={localappdata}\Programs\Kova
DefaultGroupName=Kova
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\build\installer
OutputBaseFilename=Kova-Setup-{#AppVersion}
SetupIconFile=kova.ico
UninstallDisplayIcon={app}\Kova.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes

[Languages]
Name: "hungarian"; MessagesFile: "compiler:Languages\Hungarian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\build\dist\Kova\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Kova"; Filename: "{app}\Kova.exe"
Name: "{autodesktop}\Kova"; Filename: "{app}\Kova.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Kova.exe"; Description: "{cm:LaunchProgram,Kova}"; Flags: nowait postinstall skipifsilent
