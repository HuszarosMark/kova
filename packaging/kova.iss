; Inno Setup script – build with: iscc packaging\kova.iss  (after PyInstaller)
; One installer, three programs (selectable): Kova, Kova RAG, Kova LoRa – they share one runtime folder.
#define AppName "Kova"
#ifndef AppVersion
  #define AppVersion "0.6.1"
#endif

[Setup]
AppId={{6F2C7A1E-4B7D-4E3A-9C55-2B1D0E8A7A0BA}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName=Kova {#AppVersion} (Kova, Kova RAG, Kova LoRa)
AppPublisher=Kova
AppComments=Helyi agent harness, tudásbázis és LoRA tanítás helyi LLM-ekhez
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
LZMADictionarySize=65536
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes

[Languages]
Name: "hungarian"; MessagesFile: "compiler:Languages\Hungarian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Types]
Name: "full"; Description: "Mindhárom program"
Name: "custom"; Description: "Egyéni választás"; Flags: iscustom

[Components]
Name: "core"; Description: "Kova – agent, chat, bővítmények, modellek"; Types: full custom
Name: "rag"; Description: "Kova RAG – tudásbázisok, dokumentumokból válaszol"; Types: full
Name: "lora"; Description: "Kova LoRa – LoRA tanítás, exportálás Ollamába"; Types: full

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; shared runtime (needed by any of the three)
Source: "..\build\dist\Kova\_internal\*"; DestDir: "{app}\_internal"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\build\dist\Kova\Kova.exe"; DestDir: "{app}"; Components: core; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova RAG.exe"; DestDir: "{app}"; Components: rag; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova LoRa.exe"; DestDir: "{app}"; Components: lora; Flags: ignoreversion

[InstallDelete]
; a component unticked on reinstall is removed
Type: files; Name: "{app}\Kova RAG.exe"; Check: not WizardIsComponentSelected('rag')
Type: files; Name: "{app}\Kova LoRa.exe"; Check: not WizardIsComponentSelected('lora')
Type: files; Name: "{app}\Kova.exe"; Check: not WizardIsComponentSelected('core')

[Icons]
Name: "{autoprograms}\Kova"; Filename: "{app}\Kova.exe"; AppUserModelID: "Kova.core"; Components: core
Name: "{autoprograms}\Kova RAG"; Filename: "{app}\Kova RAG.exe"; AppUserModelID: "Kova.rag"; Components: rag
Name: "{autoprograms}\Kova LoRa"; Filename: "{app}\Kova LoRa.exe"; AppUserModelID: "Kova.lora"; Components: lora
Name: "{autodesktop}\Kova"; Filename: "{app}\Kova.exe"; AppUserModelID: "Kova.core"; Components: core; Tasks: desktopicon
Name: "{autodesktop}\Kova RAG"; Filename: "{app}\Kova RAG.exe"; AppUserModelID: "Kova.rag"; Components: rag; Tasks: desktopicon
Name: "{autodesktop}\Kova LoRa"; Filename: "{app}\Kova LoRa.exe"; AppUserModelID: "Kova.lora"; Components: lora; Tasks: desktopicon

[Run]
Filename: "{app}\Kova.exe"; Description: "{cm:LaunchProgram,Kova}"; Components: core; Flags: nowait postinstall skipifsilent
Filename: "{app}\Kova RAG.exe"; Description: "{cm:LaunchProgram,Kova RAG}"; Components: rag; Flags: nowait postinstall skipifsilent unchecked
Filename: "{app}\Kova LoRa.exe"; Description: "{cm:LaunchProgram,Kova LoRa}"; Components: lora; Flags: nowait postinstall skipifsilent unchecked
