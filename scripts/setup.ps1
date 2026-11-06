<#
.SYNOPSIS
  One-time setup for DocuMind on Windows (also runs on PowerShell 7 elsewhere).

.DESCRIPTION
  Checks Node/Python/Git, creates apps/api/.venv, installs backend requirements,
  runs npm install in apps/web, and copies the .env.example files if the real
  env files do not exist yet (existing files are never overwritten).

  Run from the project root:
    powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$ApiDir = Join-Path $Root 'apps/api'
$WebDir = Join-Path $Root 'apps/web'
$OnWindows = ($env:OS -eq 'Windows_NT')

$MinNode = [version]'20.9.0'
$MinPython = [version]'3.10'
$MaxPython = [version]'3.14'

function Write-Step([string]$Message) { Write-Host ""; Write-Host "==> $Message" -ForegroundColor Cyan }
function Write-Ok([string]$Message) { Write-Host "    OK: $Message" -ForegroundColor Green }
function Write-Warn([string]$Message) { Write-Host "    WARNING: $Message" -ForegroundColor Yellow }
function Stop-Setup([string]$Message) {
    Write-Host ""
    Write-Host "ERROR: $Message" -ForegroundColor Red
    Write-Host "See the Troubleshooting section of README.md for help." -ForegroundColor Red
    exit 1
}

# Runs a native command with stderr tolerated (Windows PowerShell 5.1 turns native
# stderr into errors under 'Stop'); callers check $LASTEXITCODE.
function Invoke-Native([string]$Exe, [string[]]$Arguments) {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & $Exe @Arguments } finally { $ErrorActionPreference = $previous }
}

function Get-NativeText([string]$Exe, [string[]]$Arguments) {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $text = (& $Exe @Arguments 2>&1 | ForEach-Object { "$_" } | Select-Object -Last 1)
        if ($LASTEXITCODE -ne 0) { return $null }
        return $text
    } catch {
        return $null
    } finally {
        $ErrorActionPreference = $previous
    }
}

function Copy-IfMissing([string]$Source, [string]$Target) {
    if (Test-Path -LiteralPath $Target) {
        Write-Ok "$Target already exists (left unchanged)"
    } elseif (Test-Path -LiteralPath $Source) {
        Copy-Item -LiteralPath $Source -Destination $Target
        Write-Ok "created $Target from $(Split-Path -Leaf $Source)"
    } else {
        Write-Warn "$Source not found; skipped"
    }
}

Write-Host "DocuMind setup" -ForegroundColor White
Write-Host "Project root: $Root"

# ---- Node.js / npm ----
Write-Step "Checking Node.js and npm (need Node $MinNode or newer; 20 LTS and 22 LTS are fine)"
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Stop-Setup "Node.js was not found. Install the LTS version from https://nodejs.org (or run: winget install OpenJS.NodeJS.LTS), then open a NEW PowerShell window and re-run this script."
}
$nodeText = Get-NativeText 'node' @('--version')
if (-not $nodeText -or $nodeText -notmatch '^v(\d+\.\d+\.\d+)') {
    Stop-Setup "Could not read the Node.js version (got: '$nodeText')."
}
$nodeVersion = [version]$Matches[1]
if ($nodeVersion -lt $MinNode) {
    Stop-Setup "Node.js $nodeVersion is too old. DocuMind's frontend (Next.js 16) needs Node $MinNode or newer. Install the current LTS from https://nodejs.org and open a NEW PowerShell window."
}
Write-Ok "Node.js $nodeVersion"
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Stop-Setup "npm was not found. It ships with Node.js; reinstall Node.js from https://nodejs.org."
}
$npmText = Get-NativeText 'npm' @('--version')
Write-Ok "npm $npmText"

# ---- Git (optional for running the app) ----
Write-Step "Checking Git (optional for running the app)"
if (Get-Command git -ErrorAction SilentlyContinue) {
    Write-Ok (Get-NativeText 'git' @('--version'))
} else {
    Write-Warn "Git was not found. The app runs without it; install from https://git-scm.com if you want version control."
}

# ---- Python ----
Write-Step "Checking Python (need $MinPython to $MaxPython)"
$candidates = @(
    @{ Exe = 'py'; Args = @('-3.13') },
    @{ Exe = 'py'; Args = @('-3.12') },
    @{ Exe = 'py'; Args = @('-3.11') },
    @{ Exe = 'py'; Args = @('-3.10') },
    @{ Exe = 'py'; Args = @('-3') },
    @{ Exe = 'python'; Args = @() },
    @{ Exe = 'python3'; Args = @() }
)
$pythonExe = $null
$pythonArgs = @()
$pythonVersion = $null
$rejected = @()
foreach ($candidate in $candidates) {
    if (-not (Get-Command $candidate.Exe -ErrorAction SilentlyContinue)) { continue }
    $probe = $candidate.Args + @('-c', 'import sys; print("%d.%d.%d" % sys.version_info[:3])')
    $text = Get-NativeText $candidate.Exe $probe
    # The Microsoft Store "python.exe" stub prints a message instead of a version; skip it.
    if (-not $text -or $text -notmatch '^(\d+)\.(\d+)\.(\d+)$') { continue }
    $found = [version]$text
    $short = [version]("{0}.{1}" -f $found.Major, $found.Minor)
    if ($short -ge $MinPython -and $short -le $MaxPython) {
        $pythonExe = $candidate.Exe
        $pythonArgs = $candidate.Args
        $pythonVersion = $found
        break
    }
    $rejected += $text
}
if (-not $pythonExe) {
    $extra = ''
    if ($rejected.Count -gt 0) { $extra = " Found unsupported version(s): $($rejected -join ', ')." }
    Stop-Setup "No supported Python ($MinPython-$MaxPython) was found.$extra Install Python 3.12 or 3.13 from https://www.python.org/downloads/windows/ (tick 'Add python.exe to PATH' and keep the 'py launcher' option), then open a NEW PowerShell window."
}
$pythonLabel = (@($pythonExe) + $pythonArgs) -join ' '
Write-Ok "Python $pythonVersion (via '$pythonLabel')"

# ---- Backend: venv + requirements ----
Write-Step "Setting up the backend in apps/api/.venv"
$venvDir = Join-Path $ApiDir '.venv'
if ($OnWindows) { $venvPython = Join-Path $venvDir 'Scripts/python.exe' } else { $venvPython = Join-Path $venvDir 'bin/python' }

if (-not (Test-Path -LiteralPath $venvPython)) {
    $venvArgs = $pythonArgs + @('-m', 'venv')
    if (Test-Path -LiteralPath $venvDir) { $venvArgs += '--clear' }
    $venvArgs += $venvDir
    Invoke-Native $pythonExe $venvArgs
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $venvPython)) {
        Stop-Setup "Could not create the virtual environment at $venvDir."
    }
    Write-Ok "created virtual environment"
} else {
    Write-Ok "virtual environment already exists"
}

Invoke-Native $venvPython @('-m', 'pip', 'install', '--upgrade', 'pip', '--disable-pip-version-check')
if ($LASTEXITCODE -ne 0) { Write-Warn "pip upgrade failed; continuing with the bundled pip." }

Invoke-Native $venvPython @('-m', 'pip', 'install', '-r', (Join-Path $ApiDir 'requirements.txt'), '--disable-pip-version-check')
if ($LASTEXITCODE -ne 0) {
    Stop-Setup "pip install failed. Check your internet connection / proxy, then re-run this script."
}
Invoke-Native $venvPython @('-c', 'import fastapi, uvicorn, pydantic_settings')
if ($LASTEXITCODE -ne 0) { Stop-Setup "Backend packages did not import after install." }
Write-Ok "backend dependencies installed"

Copy-IfMissing (Join-Path $ApiDir '.env.example') (Join-Path $ApiDir '.env')

# ---- Frontend: npm install ----
Write-Step "Installing frontend packages in apps/web (this can take a few minutes)"
Push-Location $WebDir
try {
    Invoke-Native 'npm' @('install', '--no-audit', '--no-fund')
    if ($LASTEXITCODE -ne 0) {
        Stop-Setup "npm install failed. Check your internet connection / proxy. If the error mentions EPERM or locked files, close editors and antivirus scans, delete apps\web\node_modules, and re-run."
    }
} finally {
    Pop-Location
}
Write-Ok "frontend dependencies installed"

Copy-IfMissing (Join-Path $WebDir '.env.example') (Join-Path $WebDir '.env.local')

Write-Host ""
Write-Host "Setup complete." -ForegroundColor Green
Write-Host "Start the apps in two separate PowerShell windows, from the project root:"
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts\start-api.ps1"
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts\start-web.ps1"
Write-Host "Then open http://localhost:3000"
