param([Parameter(Mandatory=$true)][string]$Root)
$ErrorActionPreference='Stop'
function FetchPackage($url,$file,$hash){
 if(!(Test-Path -LiteralPath $file) -or (Get-FileHash -LiteralPath $file).Hash -ne $hash){
  Write-Host "Downloading $(Split-Path $file -Leaf)..."
  curl.exe -fsSL --retry 3 --connect-timeout 25 --max-time 1200 -o "$file.part" $url
  if($LASTEXITCODE -or (Get-FileHash -LiteralPath "$file.part").Hash -ne $hash){throw "Could not verify $url"}
  Move-Item -LiteralPath "$file.part" -Destination $file -Force
 }
}
function ExtractTool($url,$hash,$target,$test){
 if(Test-Path -LiteralPath $test){return}
 $file=Join-Path $Root ($url.Split('/')[-1])
 FetchPackage $url $file $hash
 [void][IO.Directory]::CreateDirectory($target)
 tar.exe -xf $file -C $target
 if($LASTEXITCODE -or !(Test-Path $test)){throw "Extraction failed for $file"}
}
$gitRoot="$env:ProgramFiles\Git"
if(!(Test-Path "$gitRoot\usr\bin\msys-2.0.dll")){
 $gitRoot="$env:LOCALAPPDATA\Programs\Git"
 if(!(Test-Path "$gitRoot\usr\bin\msys-2.0.dll")){
  winget.exe install -e --id Git.Git --source winget --accept-package-agreements --accept-source-agreements --silent
  if(Test-Path "$env:ProgramFiles\Git\usr\bin\msys-2.0.dll"){$gitRoot="$env:ProgramFiles\Git"}
 }
}
if(!(Test-Path "$gitRoot\usr\bin\msys-2.0.dll")){throw 'Git for Windows with Bash is required.'}
$env:Path="$gitRoot\cmd;$Root\bin;$Root;$env:Path"
$github='https://github.com'
ExtractTool "$github/fastfetch-cli/fastfetch/releases/download/2.73.1/fastfetch-windows-amd64.zip" '1fa6d2e258d128c4853aa28e1adaa66e67aaa407efa87b30a4d742c71f3e593c' $Root "$Root\fastfetch.exe"
ExtractTool "$github/starship/starship/releases/download/v1.28.1/starship-x86_64-pc-windows-msvc.zip" '902e7e321b0021e88a27d4faabd0d04798346a18721b857f139ef62e2d532601' $Root "$Root\starship.exe"
$msys='https://repo.msys2.org/msys/x86_64'
ExtractTool "$msys/tmux-3.8.a-1-x86_64.pkg.tar.zst" 'D9F56BA4D385C2E160654EE7546FCEB2FC47C0A67EC8B7587CEBDAD0CDD174D1' "$Root\msys" "$Root\msys\usr\bin\tmux.exe"
ExtractTool "$msys/libevent-2.1.13-5-x86_64.pkg.tar.zst" 'E20493A5903ABAA4F212F1527927097F33BD9073C0628EF35CA0E074C8EE79CC' "$Root\msys" "$Root\msys\usr\bin\msys-event_core-2-1-7.dll"
ExtractTool "$github/neovim/neovim/releases/download/v0.13.0/nvim-win64.zip" '9d740f043722c2c400d36d8ca3fd2e56b8b4438c2dc52e4070111a91194537b8' $Root "$Root\nvim-win64\bin\nvim.exe"
$rg='ripgrep-16.0.0-x86_64-pc-windows-msvc'
$fd='fd-v10.5.2-x86_64-pc-windows-msvc'
ExtractTool "$github/BurntSushi/ripgrep/releases/download/16.0.0/$rg.zip" 'f418ae83e63046a94a7b5f3a44bf3a169f66e689164856ecee02547131c73931' $Root "$Root\$rg\rg.exe"
ExtractTool "$github/sharkdp/fd/releases/download/v10.5.2/$fd.zip" '7edac75ef96b7e9a01ebb251a21ee86ea365a09adcfb865f1ec3346a906153b6' $Root "$Root\$fd\fd.exe"
Copy-Item "$Root\$rg\rg.exe","$Root\$fd\fd.exe" "$Root\bin" -Force
if(!(Test-Path "$Root\w64devkit\bin\gcc.exe")){
 FetchPackage "$github/skeeto/w64devkit/releases/download/v2.12.1/w64devkit-x64-2.12.1.7z.exe" "$Root\devkit.exe" '4b83a2d99084cd47a63d7845cfcf6cb21423a2b941ef59f7b17d152d82e3333a'
 Push-Location $Root
 try{ & .\devkit.exe -y -o. | Out-Null }finally{Pop-Location}
 if(!(Test-Path "$Root\w64devkit\bin\gcc.exe")){throw 'C compiler extraction failed.'}
}
$cfg="$Root\editor\config\nvim"
if(!(Test-Path "$cfg\init.lua")){
 if(!(Test-Path "$Root\Astro\.git")){
  git clone --quiet --filter=blob:none https://github.com/AstroNvim/template.git "$Root\Astro"
  if($LASTEXITCODE){throw 'AstroNvim template download failed.'}
 }
 git -C "$Root\Astro" checkout -q 84b6c9957f7aa36611b963f017bc082a6d60e64f
 if($LASTEXITCODE){throw 'AstroNvim template checkout failed.'}
 [void][IO.Directory]::CreateDirectory($cfg)
 Copy-Item "$Root\Astro\lua","$Root\Astro\init.lua","$Root\Astro\.neoconf.json","$Root\Astro\.luarc.json","$PSScriptRoot\lazy-lock.json" $cfg -Recurse -Force
}
Write-Host 'Preparing AstroNvim and Tree-sitter...'
$lazy="$Root\editor\data\nvim-data\lazy"
if(!(Test-Path "$lazy\lazy.nvim\lua\lazy\init.lua")){
 git clone -q --filter=blob:none https://github.com/folke/lazy.nvim.git "$lazy\lazy.nvim"
 if($LASTEXITCODE){throw 'lazy.nvim download failed.'}
 git -C "$lazy\lazy.nvim" checkout -q bd97f99410c0297f142a22fed82620876ac78a49
 if($LASTEXITCODE){throw 'lazy.nvim checkout failed.'}
}
$nv="$Root\bin\nvim.cmd"
$prior=$ErrorActionPreference
$ErrorActionPreference='Continue'
try{
 if(!(Test-Path "$Root\editor\data\nvim-data\mason\bin\tree-sitter.cmd") -or !(Test-Path "$lazy\AstroNvim\lua\astronvim\init.lua")){
  & $nv --headless '+Lazy! install' '+MasonToolsInstallSync' +qa *> "$Root\astro-install.log"
 }
 $test="$Root\editor\data\nvim-data\site\parser"
 if(@('lua','vim','vimdoc','query','python','bash','c','markdown','markdown_inline' | Where-Object {!(Test-Path "$test\$_.so")}).Count){
  & $nv --headless "+lua require('nvim-treesitter').install({'lua','vim','vimdoc','query','python','bash','c','markdown','markdown_inline'}):wait(300000)" +qa *> "$Root\parsers.log"
 }
}finally{$ErrorActionPreference=$prior}
if(!(Test-Path "$lazy\AstroNvim\lua\astronvim\init.lua") -or !(Test-Path "$test\lua.so")){throw "Incomplete AstroNvim installation. See $Root\astro-install.log and parsers.log."}
[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false)
$init=(& "$Root\starship.exe" init powershell --print-full-init) -join "`r`n"
if(!$init -or $LASTEXITCODE){throw 'Starship initialization failed.'}
[IO.File]::WriteAllText("$Root\prompt.ps1",$init,[Text.Encoding]::UTF8)
