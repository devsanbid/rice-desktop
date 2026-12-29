$ErrorActionPreference='Stop'
$b=Join-Path $PSScriptRoot 'RiceKit'
$zip=Join-Path $PSScriptRoot 'kit-build.zip'
$exe=Join-Path $PSScriptRoot 'RiceDesktop-Setup.exe'
$pkg=Join-Path $b 'Flow\packages\FlowLauncher-2.1.4-full.nupkg'
$expected='DBA6326C0A71AE1ADA60FF01AEC379C17195A745429EC0C6558A9D33797612DC'
if(!(Test-Path -LiteralPath $pkg)){
 $tmp=Join-Path $env:TEMP ("RiceFlow-"+[guid]::NewGuid().ToString("N")+".nupkg")
 try{
  curl.exe --fail --location --retry 2 --output $tmp 'https://github.com/Flow-Launcher/Flow.Launcher/releases/download/v2.1.4/FlowLauncher-2.1.4-full.nupkg'
  if($LASTEXITCODE -or (Get-FileHash -LiteralPath $tmp).Hash -ne $expected){throw 'Flow package download or checksum failed'}
  Move-Item -LiteralPath $tmp -Destination $pkg
 }finally{if(Test-Path -LiteralPath $tmp){Remove-Item -LiteralPath $tmp}}
}
if((Get-FileHash -LiteralPath $pkg).Hash -ne $expected){throw 'Flow package checksum failed'}
Add-Type -AssemblyName System.IO.Compression.FileSystem
if(Test-Path $zip){Remove-Item -LiteralPath $zip}
[IO.Compression.ZipFile]::CreateFromDirectory($b,$zip,[IO.Compression.CompressionLevel]::Fastest,$false)
$fx="$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319"
& "$fx\csc.exe" /nologo /target:exe /platform:x64 /optimize+ /r:"$fx\System.IO.Compression.dll" /r:"$fx\System.IO.Compression.FileSystem.dll" /resource:"$zip",Kit.zip /out:"$exe" "$b\Bootstrap.cs"
if($LASTEXITCODE){throw 'Compilation failed'}
& $exe --check
if($LASTEXITCODE){throw 'Test failed'}
