# setup-terminal.ps1
# One-command setup for PowerShell (pwsh) and CMD (Clink) with GitHub Gist auto-cache + fallback

$ErrorActionPreference = "Continue"
$ompGist  = "https://gist.githubusercontent.com/jlyons789/84706232f38edb6e71ac43da45f5f0d9/raw"
$ompDir   = "$HOME\.config\oh-my-posh"
$ompTheme = "$ompDir\jl789_craver.omp.json"

Write-Host "==> Setting up Terminal Oh My Posh (Gist + Local Cache)..." -ForegroundColor Cyan

# 1. Install Oh My Posh if missing
if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Oh My Posh via winget..." -ForegroundColor Yellow
    winget install JanDeDobbeleer.OhMyPosh -s winget --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "Oh My Posh already installed." -ForegroundColor Green
}

# 2. Create theme cache dir & fetch initial copy
New-Item -ItemType Directory -Force -Path $ompDir | Out-Null
try {
    Invoke-WebRequest -Uri $ompGist -OutFile "$ompTheme.tmp" -TimeoutSec 5 -ErrorAction Stop
    Move-Item -Path "$ompTheme.tmp" -Destination $ompTheme -Force
    Write-Host "Cached theme to $ompTheme" -ForegroundColor Green
} catch {
    if (Test-Path "$ompTheme.tmp") { Remove-Item "$ompTheme.tmp" -Force }
    Write-Host "Warning: Could not reach GitHub Gist right now. Will use local cache if present." -ForegroundColor Yellow
}

# 3. Configure PowerShell ($PROFILE)
$profileDir = Split-Path $PROFILE
if (-not (Test-Path $profileDir)) { New-Item -ItemType Directory -Force -Path $profileDir | Out-Null }
if (-not (Test-Path $PROFILE))    { New-Item -ItemType File -Force -Path $PROFILE | Out-Null }

$pwshMarker = "# >>> oh-my-posh gist-cache >>>"
$pwshEnd    = "# <<< oh-my-posh gist-cache <<<"
$pwshBlock  = @"
$pwshMarker
`$ompTheme = "`$HOME\.config\oh-my-posh\jl789_craver.omp.json"
`$ompGist  = "$ompGist"
New-Item -ItemType Directory -Force -Path (Split-Path `$ompTheme) | Out-Null
try {
    Invoke-WebRequest -Uri `$ompGist -OutFile "`$ompTheme.tmp" -TimeoutSec 2 -ErrorAction Stop
    Move-Item -Path "`$ompTheme.tmp" -Destination `$ompTheme -Force
} catch {
    if (Test-Path "`$ompTheme.tmp") { Remove-Item "`$ompTheme.tmp" -Force }
}
oh-my-posh init pwsh --config `$ompTheme | Invoke-Expression
$pwshEnd
"@

$existingProfile = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue
if ($null -eq $existingProfile) { $existingProfile = "" }

if ($existingProfile -match [regex]::Escape($pwshMarker)) {
    $pattern = "(?s)" + [regex]::Escape($pwshMarker) + ".*?" + [regex]::Escape($pwshEnd)
    $updatedProfile = [regex]::Replace($existingProfile, $pattern, $pwshBlock)
} else {
    $updatedProfile = $existingProfile.TrimEnd() + "`r`n`r`n" + $pwshBlock + "`r`n"
}
Set-Content -Path $PROFILE -Value $updatedProfile -Encoding UTF8
Write-Host "Updated PowerShell profile: $PROFILE" -ForegroundColor Green

# 4. Install & configure Clink for CMD
if (-not (Get-Command clink -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Clink via winget..." -ForegroundColor Yellow
    winget install chrisant996.Clink -s winget --accept-package-agreements --accept-source-agreements
}

$clinkDir = "$env:LocalAppData\clink"
New-Item -ItemType Directory -Force -Path $clinkDir | Out-Null

$clinkExe = if (Get-Command clink -ErrorAction SilentlyContinue) { "clink" } else { "${env:ProgramFiles(x86)}\clink\clink.bat" }
if (Test-Path $clinkExe -ErrorAction SilentlyContinue -or (Get-Command clink -ErrorAction SilentlyContinue)) {
    & $clinkExe autorun install | Out-Null
    Write-Host "Enabled Clink autorun for CMD." -ForegroundColor Green
}

$luaPath = "$clinkDir\oh-my-posh.lua"
$luaContent = @"
local dir   = os.getenv("USERPROFILE") .. "\\.config\\oh-my-posh"
local theme = dir .. "\\jl789_craver.omp.json"
local tmp   = theme .. ".tmp"
local gist  = "$ompGist"

os.execute('if not exist "' .. dir .. '" mkdir "' .. dir .. '"')
os.execute('curl -fsSL --max-time 2 "' .. gist .. '" -o "' .. tmp .. '" >nul 2>&1 && move /y "' .. tmp .. '" "' .. theme .. '" >nul 2>&1 || del /f /q "' .. tmp .. '" >nul 2>&1')

load(io.popen('oh-my-posh init cmd --config "' .. theme .. '"'):read("*a"))()
"@
Set-Content -Path $luaPath -Value $luaContent -Encoding UTF8
Write-Host "Updated CMD Clink script: $luaPath" -ForegroundColor Green

Write-Host "`nDone! Open a new PowerShell or CMD tab (or run '. `$PROFILE') to see your theme." -ForegroundColor Cyan

# 5. Install CaskaydiaCove Nerd Font Mono if missing & set in Windows Terminal
$fontName = "CaskaydiaCove Nerd Font Mono"
$fontFilePattern = "CaskaydiaCoveNerdFontMono-*.ttf"
$userFontsDir = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
$sysFontsDir  = "$env:WINDIR\Fonts"

$fontInstalled = (Test-Path "$userFontsDir\$fontFilePattern") -or (Test-Path "$sysFontsDir\$fontFilePattern")
if (-not $fontInstalled) {
    Write-Host "Installing $fontName..." -ForegroundColor Yellow
    $zipPath = "$env:TEMP\CascadiaCode.zip"
    $extractDir = "$env:TEMP\CascadiaCode-NF"
    $url = "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/CascadiaCode.zip"

    try {
        Invoke-WebRequest -Uri $url -OutFile $zipPath -ErrorAction Stop
        if (Test-Path $extractDir) { Remove-Item -Recurse -Force $extractDir }
        Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force

        New-Item -ItemType Directory -Force -Path $userFontsDir | Out-Null
        $regPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
        Get-ChildItem -Path $extractDir -Filter $fontFilePattern | ForEach-Object {
            $dest = Join-Path $userFontsDir $_.Name
            Copy-Item -Path $_.FullName -Destination $dest -Force
            $displayName = ($_.BaseName -replace "CaskaydiaCoveNerdFontMono-", "CaskaydiaCove Nerd Font Mono ") + " (TrueType)"
            Set-ItemProperty -Path $regPath -Name $displayName -Value $dest -ErrorAction SilentlyContinue
        }
        Remove-Item -Force $zipPath -ErrorAction SilentlyContinue
        Remove-Item -Recurse -Force $extractDir -ErrorAction SilentlyContinue
        Write-Host "Installed $fontName." -ForegroundColor Green
    } catch {
        Write-Host "Warning: Could not download/install $fontName: $_" -ForegroundColor Yellow
    }
} else {
    Write-Host "$fontName is already installed." -ForegroundColor Green
}

# Set default font in Windows Terminal settings.json (applies to PowerShell, CMD, and WSL)
$wtPaths = @(
    "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
    "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json",
    "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
)
foreach ($wtSettings in $wtPaths) {
    if (Test-Path $wtSettings) {
        try {
            $json = Get-Content $wtSettings -Raw | ConvertFrom-Json
            if (-not $json.profiles) { $json | Add-Member -NotePropertyName profiles -NotePropertyValue @{} }
            if (-not $json.profiles.defaults) { $json.profiles | Add-Member -NotePropertyName defaults -NotePropertyValue @{} }
            if (-not $json.profiles.defaults.font) { $json.profiles.defaults | Add-Member -NotePropertyName font -NotePropertyValue @{} }
            $json.profiles.defaults.font.face = $fontName
            $json | ConvertTo-Json -Depth 32 | Set-Content -Path $wtSettings -Encoding UTF8
            Write-Host "Set Windows Terminal default font to '$fontName' in: $wtSettings" -ForegroundColor Green
        } catch {
            Write-Host "Warning: Could not update $wtSettings (it may contain JSON comments)." -ForegroundColor Yellow
        }
    }
}