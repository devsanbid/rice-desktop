# Keep automation, redirected commands and editor subprocesses quiet.
$riceRoot = Join-Path $env:USERPROFILE 'RiceDesktop\Terminal'
foreach ($riceEntry in @($riceRoot,"$riceRoot\bin")) {
    if (($env:Path -split ';') -notcontains $riceEntry) { $env:Path = "$riceEntry;$env:Path" }
}
function global:Show-RiceFetch {
    $root = "$env:USERPROFILE\RiceDesktop\Terminal"
    $width = $Host.UI.RawUI.WindowSize.Width
    $size = if ($width -ge 96 -and $Host.UI.RawUI.WindowSize.Height -ge 25) { 40 } else { 28 }
    $portrait = Get-Random -Minimum 0 -Maximum 4
    $logo = "$root\logos\$portrait-$size.ans"
    $env:RICE_PORTRAIT = "$portrait"
    if ($width -lt 58) {
        [Console]::WriteLine([IO.File]::ReadAllText($logo))
        & "$root\fastfetch.exe" --config "$root\fetch.jsonc" --logo-type none --structure title:os:uptime:memory
    } else {
        & "$root\fastfetch.exe" --config "$root\fetch.jsonc" --logo-type file-raw --logo "$logo" --pipe false
    }
}
$riceArgs = [Environment]::GetCommandLineArgs()
if ($Host.Name -eq 'ConsoleHost' -and ![Console]::IsOutputRedirected -and
    ($riceArgs -contains '-NoExit' -or !($riceArgs -match '^-(c|command|commandwithargs|f|file|enc|encodedcommand|noninteractive|noni)$'))) {
    if (!$env:TERM -or $env:TERM -eq 'dumb') { $env:TERM = 'xterm-256color' }
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    $env:STARSHIP_CONFIG = "$riceRoot\starship.toml"
    if (Test-Path "$riceRoot\prompt.ps1") { . "$riceRoot\prompt.ps1" }
    Show-RiceFetch
}
Remove-Variable riceArgs,riceRoot,riceEntry -ErrorAction SilentlyContinue

