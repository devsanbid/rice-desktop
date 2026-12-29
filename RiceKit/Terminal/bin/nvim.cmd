@echo off
setlocal
set "ROOT=%~dp0.."
set "XDG_CONFIG_HOME=%ROOT%\editor\config"
set "XDG_DATA_HOME=%ROOT%\editor\data"
set "XDG_CACHE_HOME=%ROOT%\editor\cache"
set "XDG_STATE_HOME=%ROOT%\editor\state"
set "CC=gcc"
set "CXX=g++"
set "PATH=%ROOT%\bin;%ROOT%\w64devkit\bin;%PATH%"
"%ROOT%\nvim-win64\bin\nvim.exe" %*
