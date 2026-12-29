Rice Desktop for Windows 11 x64

Double-click RiceDesktop-Setup.exe from your normal Windows account. Save your work first. Setup restarts desktop utilities and can rearrange open windows. It installs into %USERPROFILE%\RiceDesktop. Keep that directory. No separate setup files are required.

Includes MotionWM 0.2.4, Caelestia Win 0.2.1, Flow Launcher 2.1.4 portable and SuperTap. WinGet installs Brave and Windows Terminal if missing. This needs internet and may show Windows approval prompts. Use a regular Windows 11 installation with App Installer and Windows app execution aliases enabled. Close any unrelated copy of Flow before running.

Ctrl+Space     Search apps in Flow Launcher
Win+Enter      Windows Terminal
Win+Shift+B    Brave
Left Win       Ignores a tap while MotionWM and SuperTap run
Win+1 to 9     MotionWM workspaces
Alt+Shift+B    Toggle the Windows taskbar
Alt+Shift+Q    Exit tiling

The bar uses MotionWM's local workspace feed. Setup hides desktop icons, chooses Windows img3 or another bundled Windows background, and hides the taskbar while tiling. Startup is enabled for the desktop components. Startup is disabled for detected entries for Comet, Ollama, Lync, Teams, Riot Client, RoxyBrowser, Epic Games, GhostDownloader, Firefox autostart and OneDrive. Cloud sync may require opening OneDrive manually. Other startup items are left alone. A protected OneDrive task may require administrator rights.

Restore by double-clicking %USERPROFILE%\RiceDesktop\Restore-RiceKit.cmd. This uses the backup from the first run of this installer, restores settings and leaves applications installed. Keep BeforeRiceKit. On the original PC the earlier Restore.ps1 is separate. Sign out and back in to refresh Windows.

Advanced
RiceDesktop-Setup.exe --check     Test the payload and configuration in a temporary directory.
RiceDesktop-Setup.exe --extract   Extract the scripts, templates and bundled applications under your profile.
This personal build is unsigned. Use only your trusted copy.
