<#
.SYNOPSIS
  Starts the DocuMind Next.js frontend (development server).

.DESCRIPTION
    powershell -ExecutionPolicy Bypass -File scripts\start-web.ps1
  Options: -Port 3000  -BindHost 127.0.0.1
  Binding to 127.0.0.1 keeps the dev server local-only, which also avoids the
  Windows Firewall prompt.
#>
[CmdletBinding()]
param(
    [string]$BindHost = '127.0.0.1',
    [int]$Port = 3000
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$WebDir = Join-Path $Root 'apps/web'
$MinNode = [version]'20.9.0'

function Test-PortInUse([string]$Address, [int]$PortNumber) {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $pending = $client.BeginConnect($Address, $PortNumber, $null, $null)
        if ($pending.AsyncWaitHandle.WaitOne(400)) {
            try { $client.EndConnect($pending); return $true } catch { return $false }
        }
        return $false
    } catch {
        return $false
    } finally {
        $client.Close()
    }
}

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: Node.js was not found. Install the LTS version from https://nodejs.org and open a NEW PowerShell window." -ForegroundColor Red
    exit 1
}
$previous = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$nodeText = (& node --version 2>&1 | ForEach-Object { "$_" } | Select-Object -Last 1)
$ErrorActionPreference = $previous
if ($nodeText -match '^v(\d+\.\d+\.\d+)') {
    if ([version]$Matches[1] -lt $MinNode) {
        Write-Host "ERROR: Node.js $($Matches[1]) is too old; Node $MinNode or newer is required. Install the current LTS from https://nodejs.org." -ForegroundColor Red
        exit 1
    }
}

if (-not (Test-Path -LiteralPath (Join-Path $WebDir 'node_modules'))) {
    Write-Host "ERROR: frontend packages are not installed (apps\web\node_modules is missing)." -ForegroundColor Red
    Write-Host "Run setup first: powershell -ExecutionPolicy Bypass -File scripts\setup.ps1" -ForegroundColor Red
    exit 1
}

if (Test-PortInUse '127.0.0.1' $Port) {
    Write-Host "ERROR: port $Port is already in use." -ForegroundColor Red
    Write-Host "Find the process with:  netstat -ano | findstr :$Port" -ForegroundColor Red
    Write-Host "Stop it (Task Manager or: taskkill /PID <pid> /F) or start on another port: -Port 3001" -ForegroundColor Red
    Write-Host "If you change the port, add the new origin to CORS_ORIGINS in apps\api\.env." -ForegroundColor Red
    exit 1
}

Write-Host "Starting DocuMind web on http://localhost:$Port  (bound to $BindHost)" -ForegroundColor Cyan
Write-Host "The backend must be running separately (scripts\start-api.ps1). Press Ctrl+C to stop."
Push-Location $WebDir
try {
    $ErrorActionPreference = 'Continue'
    & npm run dev -- -H $BindHost -p "$Port"
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $code
