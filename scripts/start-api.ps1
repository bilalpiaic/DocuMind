<#
.SYNOPSIS
  Starts the DocuMind FastAPI backend without activating the virtual environment.

.DESCRIPTION
  Calls apps/api/.venv python directly, so no execution-policy change is needed.
    powershell -ExecutionPolicy Bypass -File scripts\start-api.ps1
  Options: -Port 8000  -BindHost 127.0.0.1  -NoReload
#>
[CmdletBinding()]
param(
    [string]$BindHost = '127.0.0.1',
    [int]$Port = 8000,
    [switch]$NoReload
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$ApiDir = Join-Path $Root 'apps/api'
$OnWindows = ($env:OS -eq 'Windows_NT')

if ($OnWindows) { $venvPython = Join-Path $ApiDir '.venv/Scripts/python.exe' } else { $venvPython = Join-Path $ApiDir '.venv/bin/python' }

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

if (-not (Test-Path -LiteralPath $venvPython)) {
    Write-Host "ERROR: backend virtual environment not found at $venvPython" -ForegroundColor Red
    Write-Host "Run setup first: powershell -ExecutionPolicy Bypass -File scripts\setup.ps1" -ForegroundColor Red
    exit 1
}

if (Test-PortInUse '127.0.0.1' $Port) {
    Write-Host "ERROR: port $Port is already in use." -ForegroundColor Red
    Write-Host "Find the process with:  netstat -ano | findstr :$Port" -ForegroundColor Red
    Write-Host "Stop it (Task Manager or: taskkill /PID <pid> /F) or start on another port: -Port 8001" -ForegroundColor Red
    Write-Host "If you change the port, set NEXT_PUBLIC_API_BASE_URL in apps\web\.env.local to match." -ForegroundColor Red
    exit 1
}

$uvicornArgs = @('-m', 'uvicorn', 'app.main:app', '--host', $BindHost, '--port', "$Port")
if (-not $NoReload) { $uvicornArgs += '--reload' }

Write-Host "Starting DocuMind API on http://${BindHost}:$Port  (health: http://${BindHost}:$Port/health)" -ForegroundColor Cyan
Write-Host "Press Ctrl+C to stop."
Push-Location $ApiDir
try {
    $ErrorActionPreference = 'Continue'
    & $venvPython @uvicornArgs
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $code
