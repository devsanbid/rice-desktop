@echo off
setlocal
set "ROOT=%~dp0.."
set "GITBASE=%ProgramFiles%\Git"
if not exist "%GITBASE%\usr\bin\msys-2.0.dll" set "GITBASE=%LOCALAPPDATA%\Programs\Git"
set "PATH=%ROOT%\msys\usr\bin;%GITBASE%\usr\bin;%PATH%"
set "HOME=%USERPROFILE%"
set "SHELL=/usr/bin/bash"
set "TERM=xterm-256color"
set "LANG=en_US.UTF-8"
set "MSYSTEM=MINGW64"
"%ROOT%\msys\usr\bin\tmux.exe" %*

