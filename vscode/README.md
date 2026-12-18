# Kova Agent for VS Code

Kova's agent as a chat panel in VS Code. It works with your local or open-weight models: it writes and edits code, runs PowerShell, searches the web and reads images, and your permission settings decide what it may do without asking.

The extension is the VS Code side of [Kova](https://github.com/HuszarosMark/kova), a free, open-source (MIT) Windows desktop suite for running, grounding, fine-tuning and building open-weight language models on your own hardware. The extension starts a headless Kova server from your installed Kova and talks to it over `127.0.0.1`. The models, providers, MCP servers, skills, memory and knowledge bases are the ones you set up in the Kova app. Nothing is sent anywhere except to the model servers you configure.

## Requirements

- **Windows** and the **Kova app, 0.13.0 or later**. Download `Kova-Setup-<version>.exe` from the [latest release](https://github.com/HuszarosMark/kova/releases/latest) and run it; it needs no administrator rights. If Kova is missing, the panel shows these steps with a *Download Kova* button.
- The default install folder is `%LOCALAPPDATA%\Programs\Kova`. If yours is elsewhere, use *Kova is installed elsewhere…* in the panel, or set `kova.installPath`.
- A model set up in Kova (*Settings › Providers*, or the built-in Kova engine): llama.cpp, Ollama, LM Studio, vLLM or any OpenAI-compatible server, also on another PC in your network.
- To read images, a vision model. For a Kova engine model this means a GGUF with its `mmproj` projector loaded. A text-only model cannot read images.

## Install

1. Install the Kova app (see above).
2. In VS Code, open the Extensions view (`Ctrl+Shift+X`), search for **Kova Agent** and click *Install*. The extension is also on [Open VSX](https://open-vsx.org/), for VSCodium, Cursor and other VS Code–based editors.
   Without a marketplace: download `kova-<version>.vsix` from the [release](https://github.com/HuszarosMark/kova/releases/latest), then in the Extensions view **…** › **Install from VSIX…**.
3. Click the Kova icon in the activity bar.

## Using it

| | |
|---|---|
| **Working folder** | The open folder (the first one in a multi-root workspace). With no folder open, Kova works in your home folder. |
| **Editor context** | With *Editor context* ticked, each message carries the open file's name, the cursor line and the selected text. The chat shows only what you typed. |
| **Ask about the selection** | `Ctrl+Alt+K`, or right-click › *Kova: Ask about the selection*. |
| **Problems** | The *Problems* button adds the open file's errors and warnings to your message. |
| **Images** | Paste them (`Ctrl+V`), drop them on the panel, or use *Image*. |
| **Approvals** | A file change opens as a diff (current ↔ proposed) before you decide. *Allow* runs it once, *Always in this chat* stops asking for that tool, *Deny* refuses it. Add a note to tell Kova why. |
| **Changed files** | After each turn Kova lists the files it changed. Click one to open it, or *show changes* for a diff of what the turn changed. *Undo these changes* restores every file changed in that turn, and in later turns, to how it was before. |
| **Unsaved files** | Kova works on the files on disk. Before each message the folder's unsaved files are saved (`kova.saveBeforeSend`), so Kova sees what you see and your editor shows Kova's changes. If you edit a file while Kova changes it, VS Code offers to compare the two. |
| **History** | The history button in the panel title lists the chats of the open folder. |

Undo works through Kova's own file snapshots, not VS Code's `Ctrl+Z`: Kova writes the files to disk, so the editor's undo history does not contain its changes.

## Settings

The model, permission mode, file access and web switch are also in the panel's top bar. A change there applies to the current chat and becomes the default for new chats.

**Model.** The default, *Same as Kova app*, uses the model chosen in the Kova app and follows it when you switch there – for example to a model served by another PC on your network. Choose a model in the list to keep that model for the chat instead.

| Setting | Default | |
|---|---|---|
| `kova.fileAccess` | `workspace` | `workspace`: files are created and changed only inside the working folder. `machine`: anywhere on this computer. |
| `kova.permissionMode` | `ask` | `plan` (read only), `ask` (every change and command asks), `auto_edit` (changes and commands that stay inside the folder run; others ask), `yolo` (nothing asks). |
| `kova.webAccess` | `true` | Web search and reading web pages. Off: the web tools are not offered to the model at all. |
| `kova.includeEditorContext` | `true` | Send the open file and selection with each message. |
| `kova.saveBeforeSend` | `true` | Save the open folder's unsaved files before each message. Off: Kova does not see unsaved edits, and saving an editor after Kova changed the file overwrites Kova's change. |
| `kova.installPath` | empty | Kova's install folder. |
| `kova.serverUrl` | empty | Use a Kova server that is already running, for example the Kova app's own at `http://127.0.0.1:7860`, instead of starting one. |
| `kova.serverCommand` | empty | For developers: a command that starts a headless Kova server, for example from source. `{port}` and `{pid}` are replaced. |

### What "working folder only" means

The server enforces the file-access setting, not the panel:

- A file write or edit outside the folder is refused before it runs. It is not offered for approval.
- **Commands are checked, not sandboxed.** In *Auto-edit*, and in YOLO with `workspace`, a command runs without asking if it stays in the folder: it names no path outside it (absolute, `..`, `~`, `$env:`/`%VAR%`) and is not risky (recursive delete, package install or removal, download, `git push`/`reset --hard`/`clean`, stopping processes, registry, system or environment settings, administrator rights). Other commands ask, and the card says why. The check reads the command text; it cannot see what a script it starts will do. Use *Ask* mode to approve every command.
- Reading is not limited: Kova may read files outside the folder (for example a library's source) in every mode.
- **A folder cannot change these settings.** Permission mode, file access, web access and the server settings are read from your user settings only, so a repository's `.vscode/settings.json` cannot loosen them or run a program. The extension stays off in untrusted (Restricted Mode) workspaces.

`machine` mode with `yolo` gives the model free rein over your account. Use it only with a model and a task you trust.

## Commands

| Command | |
|---|---|
| Kova: New chat | Starts a new chat in the working folder. |
| Kova: Open an earlier chat | Lists the chats of this folder. |
| Kova: Ask about the selection | Focuses the chat with the selection as context. |
| Kova: Add problems of the open file to the chat | Same as the *Problems* button. |
| Kova: Restart the Kova server | Stops the server and starts a new one. |
| Kova: Show the server log | The server's output and startup errors. |
| Kova: Download the Kova app | Opens the latest Kova release. |

## How it works

When the panel first opens, the extension runs `Kova.exe --headless --port <free port> --parent-pid <VS Code>`. The server listens only on `127.0.0.1` and exits when VS Code closes. The chat uses the same HTTP and WebSocket API as the Kova app, and its chats are stored with Kova's other chats (in `~/.kova/kova.db`), so a VS Code chat can also be opened in the Kova app.

The server accepts browser requests only from VS Code webviews (`vscode-webview://`) and from Kova's own pages, so other web pages cannot drive it.

## Troubleshooting

| Problem | What to do |
|---|---|
| *Kova is not installed* | Install Kova 0.13.0 or later, or set `kova.installPath`. |
| *The Kova server did not start* | Look at `%USERPROFILE%\.kova\logs\kova-headless.log`, and at *Kova: Show the server log*. An older Kova (before 0.13.0) has no headless mode and opens a window instead: update it. |
| No models in the list | Set up a provider or an engine model in the Kova app first. |
| The chat uses a different model than the Kova app | The chat has its own model chosen in the list. Pick *Same as Kova app*. |
| The model ignores images or says it cannot see them | The model has no vision. Use a vision model with its `mmproj`. |
| A command asks in *Auto-edit* or YOLO | The command leaves the folder or is risky; the card says which. *Always in this chat* stops asking for commands in this chat. |
| Kova says it changed a file, but the editor shows the old text | The editor had unsaved changes, so VS Code did not reload it. Keep `kova.saveBeforeSend` on, or use *File: Revert File* to load the version on disk. |
