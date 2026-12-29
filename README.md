# Rice Desktop

[Download the Windows 11 x64 installer](https://github.com/devsanbid/rice-desktop/releases/latest/download/RiceDesktop-Setup.exe) · [All releases](https://github.com/devsanbid/rice-desktop/releases)

Sign in to GitHub with access to this private repository. Save open work and double-click **RiceDesktop-Setup.exe** from your regular Windows account. The personal build is unsigned. Windows may prompt for approval. WinGet and internet access are needed if Brave or Windows Terminal is missing.

Setup installs MotionWM 0.2.4, Caelestia Win 0.2.1, Flow Launcher 2.1.4 and SuperTap under `%USERPROFILE%\RiceDesktop` or reuses the existing MotionWM installation. It restarts desktop utilities, hides desktop icons and the taskbar, sets a Windows wallpaper and disables selected startup apps including OneDrive. Open OneDrive manually when you need syncing. [See the full startup list and requirements](RiceKit/Readme.txt).

| Shortcut | Action |
| --- | --- |
| Ctrl + Space | Search apps in Flow Launcher |
| Win + Enter | Open Windows Terminal |
| Win + Shift + B | Open Brave |
| Win + 1 through 9 | Switch workspace |
| Left Win alone | Suppress Start while SuperTap and MotionWM run |
| Alt + Shift + B | Toggle the taskbar |
| Alt + Shift + Q | Exit tiling |

## Restore

Double-click `%USERPROFILE%\RiceDesktop\Restore-RiceKit.cmd` to restore the first pre-install settings. Keep the BeforeRiceKit backup folder. Apps remain installed.

## Build and check

Clone the repository on Windows 11 x64. Run the following in Windows PowerShell from the repository root.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-RiceKit.ps1
```

The build downloads the official Flow Launcher package if needed, verifies SHA-256 and compiles the installer with the .NET Framework compiler. The other desktop binaries are included. Setup runs an isolated packaging check during the build. Run `./RiceDesktop-Setup.exe --check` to repeat it without applying settings. Use `--extract` to unpack the full kit.

The source, desktop templates and bundled third-party notices are under [RiceKit](RiceKit). The main script is [Install.ps1](RiceKit/Install.ps1).
