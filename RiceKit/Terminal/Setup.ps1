param([switch]$Restore,[switch]$Check)
$ErrorActionPreference='Stop'
$root=Join-Path $env:USERPROFILE 'RiceDesktop\Terminal'
$save="$root\Backup"
$state="$save\terminal.xml"
$docs=[Environment]::GetFolderPath('MyDocuments')
$profiles=@("$docs\WindowsPowerShell\profile.ps1","$docs\PowerShell\profile.ps1")
$tmux="$env:USERPROFILE\.tmux.conf"
$wt="$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$fonts='HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
if($Check){
 foreach($ps in Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1'){
  $errors=$null
  [void][Management.Automation.Language.Parser]::ParseFile($ps.FullName,[ref]$null,[ref]$errors)
  if($errors){throw $errors[0]}
 }
 foreach($size in 28,40){foreach($id in 0..3){
  if([IO.File]::ReadAllLines("$PSScriptRoot\logos\$id-$size.ans").Count -ne $size/2){throw 'Invalid portrait'}
 }}
 foreach($f in 'bin\nvim.cmd','bin\tmux.cmd','Fonts\JetBrainsMonoNerdFontMono-Regular.ttf','tmux.conf','starship.toml'){
  if(!(Test-Path "$PSScriptRoot\$f")){throw "Missing $f"}
 }
 if(!(Get-Content "$PSScriptRoot\lazy-lock.json" -Raw | ConvertFrom-Json).AstroNvim){throw 'Missing AstroNvim pin'}
 [void](Get-Content "$PSScriptRoot\fetch.jsonc" -Raw | ConvertFrom-Json)
 Write-Host 'PASS. Terminal scripts, font, launcher files and eight portrait sizes.'
 return
}
function SetCaps([switch]$Undo){
 $script="$root\Caps.ps1"
 $argsList="-NoProfile -ExecutionPolicy Bypass -File `"$script`""
 if($Undo){$argsList+=' -Undo'}
 try{
  $proc=Start-Process powershell.exe -ArgumentList $argsList -Verb RunAs -PassThru -Wait
  if($proc.ExitCode -eq 0){
   if(!$Undo){[IO.File]::WriteAllText("$save\caps-added",'true')}
   Write-Host 'Restart Windows to apply the Caps Lock change.'
  }elseif($proc.ExitCode -ne 10){Write-Warning 'Caps Lock mapping not changed.'}
 }catch{Write-Warning 'Administrator approval is needed to change Caps Lock. Other settings are unaffected.'}
}
if($Restore){
 if(!(Test-Path $state)){return}
 $snap=Import-Clixml $state
 foreach($entry in $snap.Files){
  if($entry.Present){Copy-Item -LiteralPath $entry.Copy -Destination $entry.Path -Force}
  elseif($entry.Path -in ($profiles+@($tmux,$wt)) -and (Test-Path -LiteralPath $entry.Path)){
   if($entry.Hash -and (Get-FileHash -LiteralPath $entry.Path).Hash -eq $entry.Hash){Remove-Item -LiteralPath $entry.Path}
   else{Write-Warning "Preserved modified file $($entry.Path). Remove the Rice Desktop block manually if needed."}
  }
 }
 foreach($font in $snap.AddedFonts){Remove-ItemProperty -Path $fonts -Name $font -ErrorAction SilentlyContinue}
 if((Test-Path "$save\policy-changed") -and (Get-ExecutionPolicy -Scope CurrentUser) -eq 'RemoteSigned'){
  try{Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy $snap.Policy -Force}catch{if((Get-ExecutionPolicy -Scope CurrentUser) -ne $snap.Policy){throw}}
 }
 if(Test-Path "$save\caps-added"){SetCaps -Undo}
 Write-Host 'Previous terminal settings restored. Downloaded tools are retained.'
 return
}
[void][IO.Directory]::CreateDirectory($save)
foreach($folder in 'bin','logos','Fonts'){
 [void][IO.Directory]::CreateDirectory("$root\$folder")
 foreach($source in Get-ChildItem "$PSScriptRoot\$folder" -File){
  $dest=Join-Path "$root\$folder" $source.Name
  if(!(Test-Path $dest) -or ($folder -ne 'Fonts' -and (Get-FileHash $source.FullName).Hash -ne (Get-FileHash $dest).Hash)){Copy-Item $source.FullName $dest -Force}
 }
}
foreach($file in 'starship.toml','fetch.jsonc','Profile.ps1','Caps.ps1','Setup.ps1','tmux.conf'){
 Copy-Item "$PSScriptRoot\$file" $root -Force
}
& "$PSScriptRoot\Tools.ps1" -Root $root
if(!(Test-Path $state)){
 $files=@()
 foreach($path in ($profiles+@($tmux,$wt))){
  $copy="$save\original-$($files.Count).bak"
  $present=Test-Path -LiteralPath $path
  if($present){Copy-Item -LiteralPath $path -Destination $copy}
  $files+=[pscustomobject]@{Path=$path;Present=$present;Copy=$copy;Hash=''}
 }
 $snap=[pscustomobject]@{Files=$files;Policy=(Get-ExecutionPolicy -Scope CurrentUser).ToString();AddedFonts=@()}
 $snap | Export-Clixml $state
}else{$snap=Import-Clixml $state}
$line='. "$env:USERPROFILE\RiceDesktop\Terminal\Profile.ps1"'
foreach($path in $profiles){
 [void][IO.Directory]::CreateDirectory((Split-Path $path))
 $text=if(Test-Path -LiteralPath $path){[IO.File]::ReadAllText($path)}else{''}
 if(!$text.Contains($line)){[IO.File]::WriteAllText($path,$text+"`r`n# Rice Desktop`r`n"+$line+"`r`n",[Text.Encoding]::UTF8)}
}
$oldTmux=if(Test-Path $tmux){[IO.File]::ReadAllText($tmux)}else{''}
if(!$oldTmux.Contains('# Rice Desktop') -and $oldTmux -ne [IO.File]::ReadAllText("$root\tmux.conf")){
 [IO.File]::WriteAllText($tmux,$oldTmux+"`n# Rice Desktop`n"+[IO.File]::ReadAllText("$root\tmux.conf"))
}
if(!(Test-Path $fonts)){New-Item $fonts -Force | Out-Null}
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class RiceFonts {
 [DllImport("gdi32.dll",CharSet=CharSet.Unicode)]public static extern int AddFontResource(string file);
 [DllImport("user32.dll")]public static extern bool PostMessage(IntPtr hwnd,int msg,IntPtr w,IntPtr l);
}
"@
foreach($file in Get-ChildItem "$root\Fonts\*.ttf"){
 $name=$file.BaseName+' (TrueType)'
 if(!(Get-ItemProperty -Path $fonts -Name $name -ErrorAction SilentlyContinue)){
  New-ItemProperty -Path $fonts -Name $name -Value $file.FullName -PropertyType String -Force | Out-Null
  $snap.AddedFonts+=@($name)
 }
 [void][RiceFonts]::AddFontResource($file.FullName)
}
[void][RiceFonts]::PostMessage([IntPtr]65535,29,[IntPtr]::Zero,[IntPtr]::Zero)
try{
 $settings=if(Test-Path $wt){Get-Content $wt -Raw -Encoding UTF8 | ConvertFrom-Json}else{[pscustomobject]@{profiles=[pscustomobject]@{defaults=[pscustomobject]@{};list=@()}}}
 $defaults=$settings.profiles.defaults
 if(!$defaults.font){$defaults | Add-Member -NotePropertyName font -NotePropertyValue ([pscustomobject]@{}) -Force}
 $defaults.font | Add-Member -NotePropertyName face -NotePropertyValue 'JetBrainsMono NFM' -Force
 if(!$defaults.font.size){$defaults.font | Add-Member -NotePropertyName size -NotePropertyValue 11 -Force}
 foreach($pair in @{background='#151522';foreground='#cdd6f4';cursorColor='#cba6f7';selectionBackground='#45475a';padding='12, 10, 12, 10'}.GetEnumerator()){
  $defaults | Add-Member -NotePropertyName $pair.Key -NotePropertyValue $pair.Value -Force
 }
 [void][IO.Directory]::CreateDirectory((Split-Path $wt))
 [IO.File]::WriteAllText($wt,($settings | ConvertTo-Json -Depth 80))
}catch{Write-Warning 'Custom Windows Terminal JSON preserved. Choose JetBrainsMono NFM in Windows Terminal settings.'}
foreach($entry in $snap.Files){if(Test-Path -LiteralPath $entry.Path){$entry.Hash=(Get-FileHash -LiteralPath $entry.Path).Hash}}
$snap | Export-Clixml $state
if((Get-ExecutionPolicy -Scope CurrentUser) -eq 'Undefined' -and (Get-ExecutionPolicy -Scope LocalMachine) -eq 'Undefined' -and (Get-ExecutionPolicy -Scope MachinePolicy) -eq 'Undefined' -and (Get-ExecutionPolicy -Scope UserPolicy) -eq 'Undefined'){
 Write-Host 'Enabling locally written PowerShell profiles with CurrentUser RemoteSigned.'
 try{Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force}catch{if((Get-ExecutionPolicy -Scope CurrentUser) -ne 'RemoteSigned'){throw}}
 if((Get-ExecutionPolicy -Scope CurrentUser) -eq 'RemoteSigned'){[IO.File]::WriteAllText("$save\policy-changed",'true')}
}
Write-Host 'Administrator approval is only needed here for the machine-wide Caps Lock to Escape mapping.'
SetCaps
Write-Host 'Open a fresh interactive PowerShell for Fastfetch, Starship, nvim and tmux.'
