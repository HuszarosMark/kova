; Inno Setup script – build with: iscc packaging\kova.iss  (after PyInstaller)
; One installer, four programs (selectable): Kova, Kova RAG, Kova LoRA, Kova LLM Builder – they share one runtime folder.
#define AppName "Kova"
#ifndef AppVersion
  #define AppVersion "0.13.8"
#endif

[Setup]
AppId={{6F2C7A1E-4B7D-4E3A-9C55-2B1D0E8A7A0BA}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName=Kova {#AppVersion} (Kova, Kova RAG, Kova LoRA, Kova LLM Builder)
AppPublisher=Kova
VersionInfoProductName=Kova
VersionInfoProductVersion={#AppVersion}
VersionInfoVersion={#AppVersion}
VersionInfoDescription=Kova setup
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
Name: "full"; Description: "Everything – all four programs + training environment (downloads ~6 GB during setup)"
Name: "basic"; Description: "Kova and Kova RAG only – no extra download"
Name: "custom"; Description: "Custom selection"; Flags: iscustom

[Components]
Name: "core"; Description: "Kova – agent, chat, extensions, models"; Types: full basic custom
Name: "rag"; Description: "Kova RAG – knowledge bases, research chat with web search"; Types: full basic
Name: "lora"; Description: "Kova LoRA – LoRA training, evaluation, llama.cpp/Ollama export (needs the training environment)"; Types: full
Name: "builder"; Description: "Kova LLM Builder – design and train small models, GGUF for Ollama (needs the training environment)"; Types: full
Name: "trainenv"; Description: "Training environment for Kova LoRA and Kova LLM Builder – + ~6 GB download during setup (PyTorch with CUDA)"; Types: full; ExtraDiskSpaceRequired: 7000000000

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
; shared runtime (needed by any of the four)
Source: "..\build\dist\Kova\_internal\*"; DestDir: "{app}\_internal"; Flags: ignoreversion recursesubdirs createallsubdirs
; bundled tools: uv, MinGit, Node.js, ripgrep, llama.cpp (Vulkan + CPU), GGUF converters, training env setup
Source: "..\build\dist\Kova\tools\*"; DestDir: "{app}\tools"; Flags: ignoreversion recursesubdirs createallsubdirs
; licences: Kova (MIT) and every bundled component
Source: "..\build\dist\Kova\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\dist\Kova\THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova.exe"; DestDir: "{app}"; Components: core; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova RAG.exe"; DestDir: "{app}"; Components: rag; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova LoRA.exe"; DestDir: "{app}"; Components: lora; Flags: ignoreversion
Source: "..\build\dist\Kova\Kova LLM Builder.exe"; DestDir: "{app}"; Components: builder; Flags: ignoreversion

[InstallDelete]
; bundled tools are replaced as a whole (a newer version may drop files)
Type: filesandordirs; Name: "{app}\tools"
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

[Code]
function TrainEnvSelected: Boolean;
begin
  Result := WizardIsComponentSelected('trainenv');
end;

function NeedsTrainEnv: Boolean;
begin
  Result := WizardIsComponentSelected('lora') or WizardIsComponentSelected('builder');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpSelectComponents then
  begin
    if TrainEnvSelected and not NeedsTrainEnv then
    begin
      if SuppressibleMsgBox('The training environment (~6 GB download) is only used by Kova LoRA and Kova LLM Builder, ' +
         'which are not selected.' + #13#10#13#10 + 'Skip the download?', mbConfirmation, MB_YESNO, IDYES) = IDYES then
        WizardSelectComponents('!trainenv');
    end
    else if NeedsTrainEnv and not TrainEnvSelected then
      SuppressibleMsgBox('Kova LoRA and Kova LLM Builder need the training environment to train.' + #13#10#13#10 +
        'Without it, they offer the download (~6 GB) the first time you open them.', mbInformation, MB_OK, IDOK);
  end;
end;

function UpdateReadyMemo(Space, NewLine, MemoUserInfoInfo, MemoDirInfo, MemoTypeInfo, MemoComponentsInfo,
  MemoGroupInfo, MemoTasksInfo: String): String;
begin
  Result := MemoDirInfo + NewLine + NewLine + MemoTypeInfo + NewLine + NewLine + MemoComponentsInfo + NewLine + NewLine;
  if MemoTasksInfo <> '' then
    Result := Result + MemoTasksInfo + NewLine + NewLine;
  if TrainEnvSelected then
    Result := Result + 'Download during setup:' + NewLine + Space +
      'Training environment – about 6 GB (PyTorch with CUDA and the training libraries), 5–20 minutes.' + NewLine +
      Space + 'Needs an internet connection. Installed into %USERPROFILE%\.kova\train-env.'
  else
    Result := Result + 'Download during setup:' + NewLine + Space + 'none';
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Params: String;
  Code, Show: Integer;
begin
  if (CurStep = ssPostInstall) and TrainEnvSelected then
  begin
    WizardForm.StatusLabel.Caption := 'Downloading the training environment (~6 GB). This takes 5–20 minutes…';
    WizardForm.FilenameLabel.Caption := 'Progress is shown in the console window.';
    Params := '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{app}\tools\setup-train-env.ps1') + '"';
    if WizardIsComponentSelected('builder') then
      Params := Params + ' -Builder';
    if WizardSilent then Show := SW_HIDE else Show := SW_SHOWNORMAL;
    if not Exec('powershell.exe', Params, '', Show, ewWaitUntilTerminated, Code) or (Code <> 0) then
      SuppressibleMsgBox('The training environment could not be installed (no internet connection?).' + #13#10#13#10 +
        'Kova LoRA and Kova LLM Builder offer the download again when you open them.' + #13#10 +
        'Log: %USERPROFILE%\.kova\logs\setup-train-env.log', mbError, MB_OK, IDOK);
  end;
end;
