<#
.SYNOPSIS
  Runs all Milestone 1 checks: backend pytest, frontend lint, frontend production build.

.DESCRIPTION
    powershell -ExecutionPolicy Bypass -File scripts\check.ps1
  Run scripts\setup.ps1 first.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$ApiDir = Join-Path $Root 'apps/api'
$WebDir = Join-Path $Root 'apps/web'
$OnWindows = ($env:OS -eq 'Windows_NT')

if ($OnWindows) { $venvPython = Join-Path $ApiDir '.venv/Scripts/python.exe' } else { $venvPython = Join-Path $ApiDir '.venv/bin/python' }
if (-not (Test-Path -LiteralPath $venvPython) -or -not (Test-Path -LiteralPath (Join-Path $WebDir 'node_modules'))) {
    Write-Host "ERROR: run setup first: powershell -ExecutionPolicy Bypass -File scripts\setup.ps1" -ForegroundColor Red
    exit 1
}

$ErrorActionPreference = 'Continue'
$failed = @()

Write-Host "==> Backend: pytest" -ForegroundColor Cyan
Push-Location $ApiDir
& $venvPython -m pytest -q
if ($LASTEXITCODE -ne 0) { $failed += 'backend pytest' }
Pop-Location

Write-Host "==> Frontend: npm run lint" -ForegroundColor Cyan
Push-Location $WebDir
& npm run lint
if ($LASTEXITCODE -ne 0) { $failed += 'frontend lint' }

Write-Host "==> Frontend: npm run build" -ForegroundColor Cyan
& npm run build
if ($LASTEXITCODE -ne 0) { $failed += 'frontend build' }
Pop-Location

Write-Host ""
if ($failed.Count -gt 0) {
    Write-Host "FAILED: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}
Write-Host "All checks passed." -ForegroundColor Green
