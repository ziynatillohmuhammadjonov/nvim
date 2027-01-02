# Windows uchun install.sh ning o'rnini bosadi: dasturlarni winget orqali o'rnatadi,
# configlarni ulaydi, nvim paketlarini o'rnatadi (-Link: faqat ulash).
#   powershell -ExecutionPolicy Bypass -File install.ps1
# Mavjud configlar o'chirilmaydi: <nom>.bak-<sana> ga ko'chiriladi.
# Fayl faqat ASCII bo'lsin: Windows PowerShell 5.1 BOM'siz UTF-8 ni buzib o'qiydi.
param([switch]$Link)
$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') { throw "Bu skript Windows uchun. Linux/macOS'da: ./install.sh" }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$config = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { $env:LOCALAPPDATA }

function Test-Cmd($name) { [bool](Get-Command $name -CommandType Application -ErrorAction SilentlyContinue) }

# Python o'rnatilmagan bo'lsa ham "python" topiladi: u Microsoft Store'ni ochadigan soxta fayl
function Test-Python {
  cmd /c 'python --version >nul 2>&1'
  $LASTEXITCODE -eq 0
}

function Test-Font {
  $keys = 'HKCU:', 'HKLM:' | ForEach-Object { "$_\Software\Microsoft\Windows NT\CurrentVersion\Fonts" }
  $names = Get-Item $keys -ErrorAction SilentlyContinue | ForEach-Object { $_.GetValueNames() }
  [bool]($names -match '^JetBrainsMono ?(Nerd Font|NF)')
}

# winget PATH'ni registrda yangilaydi, ochiq turgan oyna esa buni ko'rmaydi
function Update-Path {
  $fresh = 'Machine', 'User' | ForEach-Object { [Environment]::GetEnvironmentVariable('Path', $_) }
  $env:Path = (@($env:Path) + $fresh | Where-Object { $_ }) -join ';'
}

# winget gcc ni o'rnatib, PATH'ga qo'shmagan bo'lishi mumkin: papkasidan topib, o'zimiz qo'shamiz
function Add-Gcc {
  if (Test-Cmd gcc) { return }
  $gcc = $env:LOCALAPPDATA, $env:ProgramFiles |
    ForEach-Object { Join-Path $_ 'Microsoft\WinGet\Packages'; Join-Path $_ 'WinGet\Packages' } |
    ForEach-Object { Get-ChildItem "$_\BrechtSanders.WinLibs*\mingw*\bin\gcc.exe" -ErrorAction SilentlyContinue } |
    Select-Object -First 1
  if (-not $gcc) { return }
  $env:Path += ";$($gcc.DirectoryName)"
  $user = [Environment]::GetEnvironmentVariable('Path', 'User')
  [Environment]::SetEnvironmentVariable('Path', (@($user, $gcc.DirectoryName) | Where-Object { $_ }) -join ';', 'User')
  Write-Host "PATH    $($gcc.DirectoryName)"
}

# Papka junction orqali ulanadi: symlinkdan farqli, admin huquqi kerak emas
function Connect-Config($name, $dest) {
  $src = Join-Path $PSScriptRoot $name
  $old = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
  if ($old -and $old.LinkType -and @($old.Target)[0] -eq $src) {
    Write-Host "ok      $dest"
    return
  }
  if ($old) {
    Rename-Item -LiteralPath $dest -NewName "$(Split-Path $dest -Leaf).bak-$stamp"
    Write-Host "backup  $dest.bak-$stamp"
  }
  New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
  New-Item -ItemType Junction -Path $dest -Target $src | Out-Null
  Write-Host "link    $dest -> $src"
}

# 1. Dasturlar: borlari o'tkazib yuboriladi
if (-not $Link) {
  $apps = @(
    @{ Id = 'Neovim.Neovim'; Test = { Test-Cmd nvim } }
    @{ Id = 'Git.Git'; Test = { Test-Cmd git } }
    @{ Id = 'OpenJS.NodeJS.LTS'; Test = { Test-Cmd npm } }
    @{ Id = 'Python.Python.3.13'; Test = { Test-Python } }
    @{ Id = 'BurntSushi.ripgrep.MSVC'; Test = { Test-Cmd rg } }
    @{ Id = 'sharkdp.fd'; Test = { Test-Cmd fd } }
    @{ Id = 'junegunn.fzf'; Test = { Test-Cmd fzf } }
    @{ Id = 'JesseDuffield.lazygit'; Test = { Test-Cmd lazygit } }
    # Treesitter parserlari uchun C kompilyator
    @{ Id = 'BrechtSanders.WinLibs.POSIX.UCRT'; Test = { (Test-Cmd gcc) -or (Test-Cmd cl) } }
    @{ Id = 'Alacritty.Alacritty'; Test = { (Test-Cmd alacritty) -or (Test-Path "$env:ProgramFiles\Alacritty\alacritty.exe") } }
    @{ Id = 'DEVCOM.JetBrainsMonoNerdFont'; Test = { Test-Font } }
  )
  Update-Path
  Add-Gcc
  $missing = @($apps | Where-Object { -not (& $_.Test) })
  if ($missing -and -not (Test-Cmd winget)) {
    throw "winget topilmadi. Microsoft Store'dan 'App Installer' ni o'rnating yoki bularni qo'lda o'rnating: $($missing.Id -join ', ')"
  }
  foreach ($app in $missing) {
    Write-Host "winget  $($app.Id)"
    winget install --id $app.Id --exact --source winget --silent --accept-source-agreements --accept-package-agreements
    if ($LASTEXITCODE -ne 0) { Write-Warning "$($app.Id) o'rnatilmadi (winget kodi: $LASTEXITCODE)" }
  }
  Update-Path
  Add-Gcc
}

# 2. Configlar
Connect-Config 'lazyvim' (Join-Path $config 'nvim')
Connect-Config 'alacritty' (Join-Path $env:APPDATA 'alacritty')
# Windows Terminal: fragment faqat ko'rinish qo'shadi, foydalanuvchining settings.json iga tegmaydi
Connect-Config 'windows-terminal' (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments\nvim-config')

# 3. Pluginlar, LSP serverlar, linterlar, parserlar. Qayta yurgizish xavfsiz.
if (-not $Link) {
  foreach ($cmd in 'nvim', 'git') {
    if (-not (Test-Cmd $cmd)) { throw "'$cmd' topilmadi. O'rnatib, yangi oynada skriptni qayta yurgizing." }
  }
  if ("$(nvim --version)" -match 'NVIM v(\d+\.\d+\.\d+)' -and [version]$Matches[1] -lt [version]'0.11.2') {
    throw "Neovim $($Matches[1]) eski, 0.11.2+ kerak: winget upgrade --id Neovim.Neovim"
  }
  # Kompilyatorsiz birorta ham treesitter parser yig'ilmaydi ("cl.exe: program not found")
  if (-not $env:CC -and -not (Test-Cmd cl) -and -not (Test-Cmd gcc)) {
    throw "C kompilyator (gcc) topilmadi. Buni yurgizing: winget install --id BrechtSanders.WinLibs.POSIX.UCRT --exact --source winget ; keyin yangi oynada skriptni qayta yurgizing."
  }
  # Mason .gz fayllarni ochishi uchun gzip kerak, u Git bilan birga keladi
  $gitRoot = Split-Path (Split-Path (Split-Path (git --exec-path)))
  $env:Path += ";$(Join-Path $gitRoot 'usr\bin')"
  if (-not $env:CC -and -not (Test-Cmd cl) -and (Test-Cmd gcc)) { $env:CC = 'gcc' }

  $log = Join-Path $env:TEMP "nvim-install-$stamp.log"
  Write-Host "nvim pluginlari va paketlari o'rnatilmoqda, bir necha daqiqa olishi mumkin..."
  # PowerShell 5.1 da 'Stop' bilan stderr'ni yo'naltirish skriptni to'xtatib qo'yadi
  $ErrorActionPreference = 'Continue'
  # Lock fayl saqlab turiladi: sababi install.sh da yozilgan
  $lock = Join-Path $PSScriptRoot 'lazyvim\lazy-lock.json'
  Copy-Item $lock "$log.lock"
  nvim --headless '+Lazy! install' +qa *> $log
  Move-Item "$log.lock" $lock -Force
  nvim --headless '+Lazy! restore' +qa *>> $log
  nvim --headless -c "lua dofile(vim.fn.stdpath('config') .. '/bootstrap.lua')" *>> $log
  $ok = $LASTEXITCODE -eq 0
  Select-String -Path $log -Pattern "^(Mason|Treesitter|O'rnatilmadi): " | ForEach-Object { Write-Host $_.Line }
  if (-not $ok) {
    Write-Warning "Xato bo'ldi. To'liq log: $log. Tuzatib, skriptni qayta yurgizing."
    exit 1
  }
  Remove-Item $log
  Write-Host "Tayyor. Yangi terminal oynasini ochib, 'nvim' ni yurgizing."
}
