<div align="center">

# Rice Desktop

**A keyboard-driven Windows 11 desktop with tiling, numbered workspaces and a vertical bar.**

[**Download for Windows 11 x64**](https://github.com/devsanbid/rice-desktop/releases/latest/download/RiceDesktop-Setup.exe) &nbsp; · &nbsp; [Install](#installation) &nbsp; · &nbsp; [Shortcuts](#shortcuts) &nbsp; · &nbsp; [Restore](#restore) &nbsp; · &nbsp; [Releases](https://github.com/devsanbid/rice-desktop/releases)

![Workspace 4 selected in the lavender Caelestia sidebar on a dark blue Windows 11 desktop with the taskbar and icons hidden](docs/screenshots/desktop.jpg)

<sub>Workspace 4 &nbsp; · &nbsp; MotionWM 0.2.4 &nbsp; / &nbsp; Caelestia Win 0.2.1 &nbsp; / &nbsp; Flow Launcher 2.1.4</sub>

</div>

## Installation

1. **Prepare Windows 11 x64.** Save your work and close any separate copy of Flow Launcher. Setup restarts desktop utilities and can rearrange open windows. If Brave or Windows Terminal is missing, you’ll need internet access and WinGet from Microsoft App Installer.
2. **[Download RiceDesktop-Setup.exe](https://github.com/devsanbid/rice-desktop/releases/latest/download/RiceDesktop-Setup.exe)** and double-click it from your regular Windows account. The installer is unsigned. You can compare its SHA-256 hash with the one in the [release notes](https://github.com/devsanbid/rice-desktop/releases/latest).
3. **Wait for `Ready`.** Setup installs the desktop components, connects the bar to MotionWM and starts Flow. It keeps its files and restore tools in `%USERPROFILE%\RiceDesktop`. Leave this folder in place.
4. **Try it out.** Press <kbd>Win</kbd> + <kbd>Enter</kbd> to open Terminal, then <kbd>Win</kbd> + <kbd>Shift</kbd> + <kbd>B</kbd> to open Brave beside it. Press <kbd>Win</kbd> + <kbd>2</kbd> and watch the highlighted workspace change on the left.

> [!IMPORTANT]
> Setup hides desktop icons and the Windows taskbar, changes the wallpaper and disables selected sign-in apps, including **OneDrive**. Open OneDrive manually if you rely on file syncing. Press **Alt + Shift + B** to bring back the taskbar.

<details>
<summary>Which apps start when I sign in?</summary>

Setup enables MotionWM, Caelestia, Flow Launcher and SuperTap. It disables matching startup entries for Comet, Ollama, Lync, Teams, Riot Client, RoxyBrowser, Epic Games Launcher, GhostDownloader, Firefox and OneDrive. Windows may protect the OneDrive scheduled task. Setup leaves other startup entries alone.

</details>

## Shortcuts

Use the **left Windows key** for MotionWM. This setup uses the Hyprland-style bindings, starts with four persistent workspaces per monitor and supports up to ten. A tap of left Win alone is ignored while MotionWM and SuperTap are running. Right Win keeps its Windows behavior.

| Everyday shortcut | Action |
| --- | --- |
| <kbd>Ctrl</kbd> + <kbd>Space</kbd> | Search apps with Flow Launcher |
| <kbd>Win</kbd> + <kbd>Enter</kbd> | Open Windows Terminal |
| <kbd>Win</kbd> + <kbd>Shift</kbd> + <kbd>B</kbd> | Open Brave |
| <kbd>Win</kbd> + <kbd>1</kbd> … <kbd>9</kbd> or <kbd>0</kbd> | Jump to a workspace. **0 selects workspace 10** |
| <kbd>Win</kbd> + <kbd>O</kbd> | See all workspaces |
| <kbd>Win</kbd> + <kbd>Backspace</kbd> | Return to the previous workspace |
| <kbd>Win</kbd> + <kbd>Q</kbd> | Close the focused window |
| <kbd>Alt</kbd> + <kbd>P</kbd> | Pause or resume tiling |

### Flow Launcher

<p align="center"><img src="docs/screenshots/flow.png" width="620" alt="Flow Launcher showing Word as the first result with its app icon and a Google search below"></p>

Type an app name and press **Enter** to open the highlighted result. The numbered hints on the right let you choose a result directly.

<details>
<summary><b>Search, preview and history</b></summary>

| Keys | Action |
| --- | --- |
| ↑ / ↓ or Shift + Tab / Tab | Select the previous or next result |
| Page Up / Page Down | Move a page at a time |
| Enter / Alt + number | Open the selected result or a numbered result |
| Ctrl + Tab | Autocomplete the query |
| F1 | Preview a result when supported |
| Ctrl + O | Open the result’s context menu |
| Ctrl + I | Open Flow settings |
| Ctrl + H | Show search history |
| Alt + ↑ / ↓ | Cycle through previous queries |
| Alt + G | Open Flow's Dialog Jump in a supported file dialog |
| Esc | Dismiss the launcher |

</details>

### MotionWM

<details open>
<summary><b>Workspaces and overview</b></summary>

| Keys | Action |
| --- | --- |
| Win + Shift + number | Move the focused window to that workspace and follow it |
| Win + Alt + number | Send the window there and stay on the current workspace |
| Win + Page Up / Page Down | Switch to the previous or next workspace |
| Win + Shift + Page Up / Page Down | Take the focused window to the previous or next workspace |
| Win + Shift + mouse wheel | Step through workspaces where available |
| Win + O | Toggle overview |
| Arrows in overview | Focus a window |
| Page Up / Page Down or wheel in overview | Browse workspaces |
| Shift + wheel in overview | Scroll through columns in a scrolling workspace |
| Enter / Esc in overview | Leave overview on the centered workspace |

In overview, click a workspace to enter it or drag a window to another workspace or display.

</details>

<details>
<summary><b>Focus, move and resize windows</b></summary>

| Keys | Action |
| --- | --- |
| Win + H / J / K / L | Focus left / down / up / right |
| Win + arrow | Move a tile toward a neighbor, display or free edge |
| Win + Shift + arrow | Swap with a neighbor or transfer to an adjacent display |
| Win + M | Minimize or restore |
| Alt + Tab | Use the Windows switcher and follow the selected app |
| Alt + T | Toggle floating or tiled mode |
| Alt + Shift + T | Switch focus between tiled and floating windows |
| Alt + Shift + F | Toggle full screen |
| Alt + = / − | Increase or decrease width |
| Alt + Shift + = / − | Increase or decrease height |
| Alt + Shift + E | Enter resize mode |
| Arrows or H / J / K / L in resize mode | Adjust the tile size |
| Enter / Esc in resize mode | Finish resizing |
| Win + left-drag / right-drag | Move or resize from anywhere inside a window |
| Win + left-drag + number | Carry a window to another workspace |

</details>

<details>
<summary><b>Layouts, tab groups and scrolling columns</b></summary>

| Keys | Action |
| --- | --- |
| Win + [ / ] | Cycle to the previous or next layout |
| Alt + X | Switch between columns and rows or rotate a stack |
| Win + Alt + Shift + arrow | Use Dwindle and choose the side for the next split |
| Win + Alt + arrow | Group the focused window with a neighbor |
| Win + Alt + [ / ] | Select the previous or next tab in the group |
| Win + Alt + U | Remove the focused window from the group |
| Win + Alt + S | Switch this workspace to scrolling columns |
| Win + wheel | Scroll along the columns |
| Win + Alt + W / Win + Alt + Shift + W | Select the next or previous column width |
| Win + Alt + F | Toggle full-width column |
| Win + Alt + C | Center the focused column |

</details>

<details>
<summary><b>Caelestia panels and desktop controls</b></summary>

| Keys | Action |
| --- | --- |
| Alt + Shift + D | Open the Caelestia dashboard |
| Alt + Shift + N | Open notifications |
| Alt + Shift + P | Open the session menu |
| Alt + Shift + B | Show or hide the Windows taskbar |
| Alt + Shift + R | Redraw the tiled windows |
| Alt + Shift + O | Reload MotionWM’s configuration |
| Alt + Shift + Q | Exit MotionWM and restore the Windows taskbar |

</details>

## Restore

Double-click `%USERPROFILE%\RiceDesktop\Restore-RiceKit.cmd`, then sign out and back in. The script restores settings saved **before the first installation** and leaves installed apps in place. Keep the `BeforeRiceKit` folder alongside the restore script.

## Customize and build

| Component | Installed configuration | Source |
| --- | --- | --- |
| MotionWM | `%APPDATA%\MotionWM\config.toml` | [Layouts, gaps and bindings](RiceKit/wm.toml) |
| Caelestia | `%APPDATA%\caelestia-win\config.toml` | [Sidebar, colors and panels](RiceKit/bar.toml) |
| Flow Launcher | Open Flow and press **Ctrl + I** | [Setup defaults](RiceKit/Install.ps1) |
| SuperTap | Runs at sign-in | [Windows-key receiver](RiceKit/SuperTap.cs) |

Edit the installed configurations for local changes. The templates contain placeholders that [the installer](RiceKit/Install.ps1) fills with absolute paths. If the workspace indicator stops updating, check that `trusted_clients` in MotionWM points to the actual `caelestia-shell.exe` and restart MotionWM.

<details>
<summary><b>Build the installer from source</b></summary>

Clone this repository and run the following from its root in Windows PowerShell.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-RiceKit.ps1
```

[The build script](Build-RiceKit.ps1) downloads the official Flow Launcher package if needed, checks its SHA-256 hash and compiles the installer with the .NET Framework compiler. It then tests extraction, configuration, the startup shortcut and backup files in an isolated directory.

```powershell
.\RiceDesktop-Setup.exe --check
.\RiceDesktop-Setup.exe --extract
```

Use `--check` to repeat the test without applying desktop settings. Use `--extract` to unpack the kit under your user profile.

</details>

---

Built with [MotionWM](https://github.com/braces157/MotionWM), [Caelestia Win](https://github.com/braces157/caelestia-win) and [Flow Launcher](https://github.com/Flow-Launcher/Flow.Launcher).
