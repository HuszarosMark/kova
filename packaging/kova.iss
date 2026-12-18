; Inno Setup script – build with: iscc packaging\kova.iss  (after PyInstaller)
; One installer, four programs (selectable): Kova, Kova RAG, Kova LoRA, Kova LLM Builder – they share one runtime folder.
#define AppName "Kova"
#ifndef AppVersion
  #define AppVersion "0.11.0"
#endif

[Setup]
AppId={{6F2C7A1E-4B7D-4E3A-9C55-2B1D0E8A7A0BA}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName=Kova {#AppVersion} (Kova, Kova RAG, Kova LoRA, Kova LLM Builder)
AppPublisher=Kova
AppComments=Agent harness, knowledge bases, LoRA training and a small-model builder for local LLMs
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
Name: "english"; MessagesFile: "compiler:Default.isl"

[Types]
Name: "full"; Description: "All four programs"
Name: "custom"; Description: "Custom selection"; Flags: iscustom

[Components]
Name: "core"; Description: "Kova – agent, chat, extensions, models"; Types: full custom
Name: "rag"; Description: "Kova RAG – knowledge bases, research chat with web search"; Types: full
Name: "lora"; Description: "Kova LoRA – LoRA training, evaluation, llama.cpp/Ollama export"; Types: full
Name: "builder"; Description: "Kova LLM Builder – design and train small models, GGUF for Ollama"; Types: full

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; shared runtime (needed by any of the four)
Source: "..\build\dist\Kova\_internal\*"; DestDir: "{app}\_internal"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\build\dist\Kova\Kova.exe"; DestDir: "{app}"; Components: core; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova RAG.exe"; DestDir: "{app}"; Components: rag; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova LoRA.exe"; DestDir: "{app}"; Components: lora; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova LLM Builder.exe"; DestDir: "{app}"; Components: builder; Flags: ignoreversion

[InstallDelete]
; a component unticked on reinstall is removed
Type: files; Name: "{app}\Kova RAG.exe"; Check: not WizardIsComponentSelected('rag')
Type: files; Name: "{app}\Kova LoRA.exe"; Check: not WizardIsComponentSelected('lora')
Type: files; Name: "{app}\Kova.exe"; Check: not WizardIsComponentSelected('core')
Type: files; Name: "{app}\Kova LLM Builder.exe"; Check: not WizardIsComponentSelected('builder')
; 0.7.0 renamed "Kova LoRa" to "Kova LoRA": drop the old exe and shortcuts first so the new spelling is used
Type: files; Name: "{app}\Kova LoRa.exe"
Type: files; Name: "{autoprograms}\Kova LoRa.lnk"
Type: files; Name: "{autodesktop}\Kova LoRa.lnk"

[Icons]
Name: "{autoprograms}\Kova"; Filename: "{app}\Kova.exe"; AppUserModelID: "Kova.core"; Components: core
Name: "{autoprograms}\Kova RAG"; Filename: "{app}\Kova RAG.exe"; AppUserModelID: "Kova.rag"; Components: rag
Name: "{autoprograms}\Kova LoRA"; Filename: "{app}\Kova LoRA.exe"; AppUserModelID: "Kova.lora"; Components: lora
Name: "{autoprograms}\Kova LLM Builder"; Filename: "{app}\Kova LLM Builder.exe"; AppUserModelID: "Kova.builder"; Components: builder
Name: "{autodesktop}\Kova"; Filename: "{app}\Kova.exe"; AppUserModelID: "Kova.core"; Components: core; Tasks: desktopicon
Name: "{autodesktop}\Kova RAG"; Filename: "{app}\Kova RAG.exe"; AppUserModelID: "Kova.rag"; Components: rag; Tasks: desktopicon
Name: "{autodesktop}\Kova LoRA"; Filename: "{app}\Kova LoRA.exe"; AppUserModelID: "Kova.lora"; Components: lora; Tasks: desktopicon
Name: "{autodesktop}\Kova LLM Builder"; Filename: "{app}\Kova LLM Builder.exe"; AppUserModelID: "Kova.builder"; Components: builder; Tasks: desktopicon

[Run]
Filename: "{app}\Kova.exe"; Description: "{cm:LaunchProgram,Kova}"; Components: core; Flags: nowait postinstall skipifsilent
Filename: "{app}\Kova RAG.exe"; Description: "{cm:LaunchProgram,Kova RAG}"; Components: rag; Flags: nowait postinstall skipifsilent unchecked
Filename: "{app}\Kova LoRA.exe"; Description: "{cm:LaunchProgram,Kova LoRA}"; Components: lora; Flags: nowait postinstall skipifsilent unchecked
Filename: "{app}\Kova LLM Builder.exe"; Description: "{cm:LaunchProgram,Kova LLM Builder}"; Components: builder; Flags: nowait postinstall skipifsilent unchecked
