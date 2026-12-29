param([switch]$Check,[switch]$Restore)
$ErrorActionPreference='Stop'
$kit=$PSScriptRoot
$homeDir=Join-Path $env:USERPROFILE 'RiceDesktop'
$roam=$env:APPDATA
$startDir=[Environment]::GetFolderPath('Startup')
$defaultWM="$env:LOCALAPPDATA\Programs\MotionWM"
if($Check){
 $homeDir=Join-Path $kit ("Test User's Desktop "+[guid]::NewGuid().ToString('N'))
 $roam="$homeDir\Roaming";$defaultWM="$homeDir\MotionWM";$startDir="$homeDir\Startup"
}
$backup="$homeDir\BeforeRiceKit"
$state="$backup\state.xml"
$mc="$roam\MotionWM\config.toml";$cc="$roam\caelestia-win\config.toml"
$bar="$homeDir\Caelestia\caelestia-shell.exe"
$flowRoot="$homeDir\Flow\FlowLauncher"
$flow="$flowRoot\Flow.Launcher.exe"
$tap="$homeDir\SuperTap.exe"
$link="$startDir\MotionWM.lnk"
$wmDir=if(Test-Path "$defaultWM\MotionWMTray.exe"){$defaultWM}else{"$homeDir\MotionWM"}
$wm="$wmDir\motionwm.exe";$tray="$wmDir\MotionWMTray.exe"
$base='Software\Microsoft\Windows\CurrentVersion'
$run="$base\Run";$approved="$base\Explorer\StartupApproved"
$hk=[Microsoft.Win32.Registry]::CurrentUser
function Folder($path){[void][IO.Directory]::CreateDirectory($path)}
function WriteText($path,$text){Folder (Split-Path $path);[IO.File]::WriteAllText($path,$text)}
function ProcHere($name){Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId}
function RunningAt($exe){ProcHere ([IO.Path]::GetFileNameWithoutExtension($exe)) | Where-Object Path -eq $exe}
function StopLocal($name){ProcHere $name | Stop-Process -Force -ErrorAction SilentlyContinue}
function SameFile($one,$two){(Test-Path -LiteralPath $two) -and ((Get-FileHash -LiteralPath $one).Hash -eq (Get-FileHash -LiteralPath $two).Hash)}
function GetBrave {
 foreach($basePath in @($env:ProgramFiles,$env:LOCALAPPDATA,${env:ProgramFiles(x86)})){
  if($basePath){$candidate="$basePath\BraveSoftware\Brave-Browser\Application\brave.exe";if(Test-Path $candidate){return $candidate}}
 }
}
function GetTerminal {Test-Path "$env:LOCALAPPDATA\Microsoft\WindowsApps\wt.exe"}
function InstallMissing($id){
 Write-Host "Installing $id using WinGet..."
 if(!(Get-Command winget.exe -ErrorAction SilentlyContinue)){throw 'Install Microsoft App Installer from Microsoft Store, then rerun this file.'}
 & winget.exe install --id $id --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
}
function EnsureTree($from,$to){
 Folder $to
 foreach($item in Get-ChildItem -LiteralPath $from){
  $target=Join-Path $to $item.Name
  if($item.PSIsContainer){EnsureTree $item.FullName $target}
  elseif(!(Test-Path -LiteralPath $target)){Copy-Item -LiteralPath $item.FullName -Destination $target}
  elseif(!(SameFile $item.FullName $target)){throw "Different existing file at $target. Move it aside before installing."}
 }
}
function SetValue($key,$name,$value,$kind){
 $reg=$hk.CreateSubKey($key)
 try{$reg.SetValue($name,$value,[Microsoft.Win32.RegistryValueKind]$kind)}finally{$reg.Close()}
}
function SaveValue($key,$name){
 $reg=$hk.OpenSubKey($key)
 $val=$null;$type='String'
 if($reg){try{$val=$reg.GetValue($name,$null,'DoNotExpandEnvironmentNames');if($null -ne $val){$type=$reg.GetValueKind($name).ToString()}}finally{$reg.Close()}}
 [pscustomobject]@{Key=$key;Name=$name;Value=$val;Kind=$type}
}
function BackupDesktop {
 if(Test-Path $state){return}
 Folder $backup
 $values=@(
  foreach($n in 'CaelestiaWin','MotionWMSuperTap','RiceFlowLauncher'){SaveValue $run $n;SaveValue "$approved\Run" $n}
  SaveValue "$approved\StartupFolder" 'MotionWM.lnk'
  foreach($n in (Get-Item "HKCU:\$run" -ErrorAction SilentlyContinue).Property){
   if($n -match '^(Lync|Teams|RiotClient|electron\.app\.RoxyBrowser|EpicGamesLauncher|GhostDownloader|OneDrive|OneDriveSetup|CometUpdaterTaskUser[\d.]+|Mozilla-Firefox-\w+)$'){SaveValue "$approved\Run" $n}
  }
  foreach($n in 'Comet.lnk','Ollama.lnk'){if(Test-Path "$startDir\$n"){SaveValue "$approved\StartupFolder" $n}}
 )
 $files=@()
 foreach($path in @($mc,$cc,$prefs,$link)){
  $copy="$backup\file$($files.Count).bak";$exists=Test-Path -LiteralPath $path
  if($exists){Copy-Item -LiteralPath $path -Destination $copy -Force}
  $files+=[pscustomobject]@{Path=$path;Copy=$copy;Existed=$exists}
 }
 $task="OneDrive Startup Task-$([Security.Principal.WindowsIdentity]::GetCurrent().User.Value)"
 $t=Get-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue
 $desk=Get-ItemProperty 'HKCU:\Control Panel\Desktop'
 $hidden=(Get-ItemProperty "HKCU:\$base\Explorer\Advanced").HideIcons
 $running=@(foreach($p in 'MotionWMTray','caelestia-shell','Flow.Launcher','SuperTap'){
   $proc=ProcHere $p | Select-Object -First 1
   if($proc -and $proc.Path){$proc.Path}
 })
 [pscustomobject]@{Values=$values;Files=$files;Wallpaper=$desk.Wallpaper;Hide=[int]$hidden;Task=$(if($t -and $t.State -ne 'Disabled'){$task});Running=$running} | Export-Clixml "$state.new"
 Move-Item -LiteralPath "$state.new" -Destination $state
}
function RestoreDesktop {
 if(!(Test-Path $state)){throw 'No saved desktop settings were found.'}
 $saved=Import-Clixml $state
 if(RunningAt $wm){& $wm stop;Start-Sleep -Seconds 1}
 foreach($p in 'MotionWMTray','caelestia-shell','SuperTap','Flow.Launcher'){
  ProcHere $p | Where-Object { $_.Path -eq $tray -or $_.Path.StartsWith("$homeDir\",[StringComparison]::OrdinalIgnoreCase) } | Stop-Process -Force -ErrorAction SilentlyContinue
 }
 foreach($entry in $saved.Files){
  if($entry.Existed){Folder (Split-Path $entry.Path); Copy-Item -LiteralPath $entry.Copy -Destination $entry.Path -Force}
  elseif((Test-Path -LiteralPath $entry.Path) -and $entry.Path -in @($mc,$cc,$link,$prefs)){Remove-Item -LiteralPath $entry.Path}
 }
 foreach($v in $saved.Values){
  if($null -eq $v.Value){$reg=$hk.CreateSubKey($v.Key);$reg.DeleteValue($v.Name,$false);$reg.Close()}
  else{SetValue $v.Key $v.Name $v.Value $v.Kind}
 }
 if($saved.Task -and (Test-Path "$backup\task-changed")){try{Enable-ScheduledTask -TaskName $saved.Task | Out-Null}catch{Write-Warning "Could not restore $($saved.Task)."}}
 & "$kit\desktop.ps1" $saved.Wallpaper $saved.Hide
 foreach($exe in $saved.Running){if((Test-Path $exe) -and !(RunningAt $exe)){Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe)}}
 Write-Host 'Previous settings restored. Installed applications were kept. Sign out and back in to refresh Windows.'
}
function WriteMotionShortcut {
 Folder $startDir
 $shortcut=(New-Object -ComObject WScript.Shell).CreateShortcut($link)
 $shortcut.TargetPath=$tray;$shortcut.Arguments='';$shortcut.WorkingDirectory=$wmDir;$shortcut.Save()
}
function ConfigureStartup {
 $saved=Import-Clixml $state
 foreach($v in $saved.Values){
  if($v.Key -eq $run){continue}
  $bytes=[byte[]](@(3,0,0,0)+[BitConverter]::GetBytes([datetime]::UtcNow.ToFileTimeUtc()))
  if($v.Name -in 'MotionWM.lnk','MotionWMSuperTap','CaelestiaWin','RiceFlowLauncher'){$bytes=New-Object byte[] 12;$bytes[0]=2}
  SetValue $v.Key $v.Name $bytes Binary
 }
 foreach($item in @{CaelestiaWin=$bar;MotionWMSuperTap=$tap;RiceFlowLauncher=$flow}.GetEnumerator()){
  SetValue $run $item.Key ('"'+$item.Value+'"') String
 }
 WriteMotionShortcut
 if($saved.Task){
  try{Disable-ScheduledTask -TaskName $saved.Task | Out-Null;WriteText "$backup\task-changed" 'yes'}
  catch{Write-Warning 'OneDrive scheduled startup could not be disabled with this account.'}
 }
}
function FindPrefs {
 $app=Get-ChildItem $flowRoot -Directory -Filter 'app-*' -ErrorAction SilentlyContinue | Where-Object {Test-Path "$($_.FullName)\Flow.Launcher.exe"} | Sort-Object {[version]($_.Name.Substring(4))} -Descending | Select-Object -First 1
 if($app){return "$($app.FullName)\UserData\Settings\Settings.json"}
 return "$flowRoot\app-2.1.4\UserData\Settings\Settings.json"
}
$prefs=FindPrefs
if($Restore -and $Check){throw 'Choose either Check or Restore.'}
if($Restore){
 if(Test-Path "$homeDir\Terminal\Setup.ps1"){& "$homeDir\Terminal\Setup.ps1" -Restore}
 RestoreDesktop
 return
}
if(![Environment]::Is64BitOperatingSystem -or [Environment]::OSVersion.Version.Build -lt 22000){throw 'This kit requires Windows 11 x64.'}
Write-Host 'Preparing MotionWM, Caelestia, Flow Launcher and SuperTap...'
Folder $homeDir
if(!(Test-Path $tray)){EnsureTree "$kit\MotionWM" $wmDir}
EnsureTree "$kit\Caelestia" "$homeDir\Caelestia"
if(!(Test-Path $tap)){Copy-Item "$kit\SuperTap.exe" $tap}
if(!(SameFile "$kit\SuperTap.exe" $tap)){throw 'Existing SuperTap.exe differs from the kit.'}
if(!(Test-Path "$flowRoot\app-2.1.4\Flow.Launcher.exe") -and !(Test-Path $prefs)){
 $pkg="$kit\Flow\packages\FlowLauncher-2.1.4-full.nupkg"
 if((Get-FileHash $pkg).Hash -ne 'DBA6326C0A71AE1ADA60FF01AEC379C17195A745429EC0C6558A9D33797612DC'){throw 'Flow package integrity check failed.'}
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $stage=Join-Path $homeDir ('stage-'+[guid]::NewGuid().ToString('N'))
 [IO.Compression.ZipFile]::ExtractToDirectory($pkg,$stage)
 Folder $flowRoot
 Move-Item -LiteralPath "$stage\lib\net9.0" -Destination "$flowRoot\app-2.1.4"
 if((Split-Path $stage -Parent) -eq $homeDir -and (Split-Path $stage -Leaf) -match '^stage-[a-f0-9]{32}$'){Remove-Item -LiteralPath $stage -Recurse -Force}
}
if(!(Test-Path $flow) -or !(Test-Path "$flowRoot\Update.exe")){EnsureTree "$kit\Flow" $flowRoot}
if($Check){$browser="C:\Test User's Apps\Brave\brave.exe"}
else{
 if(!(GetTerminal)){InstallMissing Microsoft.WindowsTerminal}
 if(!(GetBrave)){InstallMissing Brave.Brave}
 $browser=GetBrave
 if(!$browser -or !(GetTerminal)){throw 'Brave or Windows Terminal is missing. Check WinGet and rerun setup.'}
}
function TomlString($value){return ('"'+$value.Replace('\','\\').Replace('"','\"')+'"')}
$cfg=[IO.File]::ReadAllText("$kit\wm.toml").Replace("'@BAR@'",(TomlString $bar)).Replace("'launch `"@BRAVE@`"'",(TomlString ('launch "'+$browser+'"')))
if($cfg.Contains('@BAR@') -or $cfg.Contains('@BRAVE@')){throw 'Unresolved path in configuration.'}
WriteText "$homeDir\motion-candidate.toml" $cfg
& $wm config-check "$homeDir\motion-candidate.toml"
if($LASTEXITCODE){throw 'MotionWM rejected its configuration.'}
$settings=if(Test-Path $prefs){Get-Content -LiteralPath $prefs -Raw -Encoding UTF8 | ConvertFrom-Json}else{[pscustomobject]@{ReleaseNotesVersion='2.1.4'}}
foreach($setting in @{FirstLaunch=$false;Hotkey='Ctrl + Space';HideOnStartup=$true;SearchQueryResultsWithDelay=$false;StartFlowLauncherOnSystemStartup=$false}.GetEnumerator()){
 $settings | Add-Member -Force -NotePropertyName $setting.Key -NotePropertyValue $setting.Value
}
function ApplyConfigs {
 WriteText $mc $cfg
 WriteText $cc ([IO.File]::ReadAllText("$kit\bar.toml"))
 WriteText $prefs ($settings | ConvertTo-Json -Depth 80)
}
if($Check){
 ApplyConfigs
 foreach($file in @($bar,$tap,$tray,$flow,$mc,$cc,$prefs,"$flowRoot\app-2.1.4\Flow.Launcher.exe")){if(!(Test-Path -LiteralPath $file)){throw "Missing $file"}}
 if((Get-Content $prefs -Raw | ConvertFrom-Json).Hotkey -ne 'Ctrl + Space'){throw 'Invalid shortcut'}
 WriteMotionShortcut
 $target=(New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath
 if($target -ne $tray){throw 'Shortcut check failed'}
 BackupDesktop
 $snap=Import-Clixml $state
 if($snap.Files.Count -ne 4 -or $snap.Values.Count -lt 7){throw 'Backup structure check failed'}
 foreach($file in $snap.Files){if(!(SameFile $file.Path $file.Copy)){throw 'Backup file check failed'}}
 & "$kit\Terminal\Setup.ps1" -Check
 Write-Host 'PASS. Extracted apps, generated configs, MotionWM validation, startup shortcut and backup round trip.'
 return
}
if((ProcHere 'Flow.Launcher' | Where-Object {!$_.Path.StartsWith("$flowRoot\",[StringComparison]::OrdinalIgnoreCase)})){throw 'Exit the separate Flow Launcher installation before installing this kit.'}
BackupDesktop
Copy-Item "$kit\Install.ps1","$kit\desktop.ps1" $backup -Force
WriteText "$homeDir\Restore-RiceKit.cmd" "@echo off`r`npowershell.exe -NoProfile -ExecutionPolicy Bypass -File `"%~dp0BeforeRiceKit\Install.ps1`" -Restore`r`npause`r`n"
try{
 Write-Host 'Applying workspace, launcher and startup settings...'
 $existingMatch=SameFile "$homeDir\motion-candidate.toml" $mc
 if(!$existingMatch -and (Test-Path $mc) -and !$bar.Contains("'") -and !$browser.Contains("'")){
  $equivalent=[IO.File]::ReadAllText("$kit\wm.toml").Replace('@BAR@',$bar).Replace('@BRAVE@',$browser)
  $existingMatch=[IO.File]::ReadAllText($mc) -ceq $equivalent
 }
 $same=$existingMatch -and (SameFile "$kit\bar.toml" $cc) -and (RunningAt $wm) -and (RunningAt $bar)
 if(!$same){
  if(ProcHere 'motionwm'){& $wm stop;Start-Sleep -Seconds 1}
  StopLocal 'MotionWMTray';StopLocal 'caelestia-shell'
 }
 $flowReady=(Test-Path $prefs) -and ((Get-Content $prefs -Raw -Encoding UTF8 | ConvertFrom-Json).Hotkey -eq 'Ctrl + Space') -and (ProcHere 'Flow.Launcher')
 if(!$flowReady){StopLocal 'Flow.Launcher'}
 if(!$same){WriteText $mc $cfg;WriteText $cc ([IO.File]::ReadAllText("$kit\bar.toml"))}
 if(!$flowReady){WriteText $prefs ($settings | ConvertTo-Json -Depth 80)}
 ConfigureStartup
 if(!(RunningAt $tap)){Start-Process $tap -WindowStyle Hidden}
 if(!(RunningAt $tray)){Start-Process $tray -WorkingDirectory $wmDir}
 if(!(RunningAt $bar)){Start-Process $bar -WorkingDirectory (Split-Path $bar)}
 if(!(ProcHere 'Flow.Launcher')){Start-Process $flow -WorkingDirectory $flowRoot}
 $image=Get-Item "$env:WINDIR\Web\Wallpaper\Windows\img3.jpg","$env:WINDIR\Web\Wallpaper\Windows\img0.jpg" -ErrorAction SilentlyContinue | Select-Object -First 1
 if(!$image){$image=Get-ChildItem "$env:WINDIR\Web\Wallpaper" -Recurse -Filter *.jpg | Select-Object -First 1}
 if($image){& "$kit\desktop.ps1" $image.FullName 1}else{& "$kit\desktop.ps1" (Get-ItemProperty 'HKCU:\Control Panel\Desktop').Wallpaper 1}
 $ok=$false
 foreach($i in 1..20){
  Start-Sleep -Seconds 1
  $pids=@((RunningAt $bar).Id)
  $connection=Get-NetTCPConnection -RemotePort 6123 -State Established -ErrorAction SilentlyContinue | Where-Object {$_.OwningProcess -in $pids}
  if($connection -and (RunningAt $wm) -and (ProcHere 'Flow.Launcher') -and (RunningAt $tap)){$ok=$true;break}
 }
 if(!$ok){throw 'Desktop startup or the native workspace connection failed.'}
 Write-Host 'Ready. Ctrl+Space opens Flow. Win+Enter opens Terminal. Win+Shift+B opens Brave. Win+number switches workspaces.' -ForegroundColor Green
 Write-Host "Restore previous settings with $homeDir\Restore-RiceKit.cmd"
}catch{
 Write-Warning $_.Exception.Message
 Write-Warning 'Restoring saved settings...'
 RestoreDesktop
 throw
}
Write-Host 'Desktop ready. Installing terminal tools and AstroNvim. Internet access is required.'
try{
 & "$kit\Terminal\Setup.ps1"
 Write-Host 'All components installed. Open a new Windows Terminal window.'
}catch{
 Write-Warning 'Desktop settings were applied. Terminal setup did not finish. Rerun the installer to retry.'
 throw
}
