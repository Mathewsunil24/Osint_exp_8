param(
    [switch]$RecreateVenv
)

<#
Helper PowerShell script to create (or recreate) the project's virtualenv,
install requirements, and launch the dashboard using the venv's Python.

Usage:
  # create venv if missing, install deps, then run
  .\run_dashboard.ps1

  # force recreate the venv (useful if existing venv is broken)
  .\run_dashboard.ps1 -RecreateVenv
#>

Set-StrictMode -Version Latest

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $repoRoot

$venvPath = Join-Path $repoRoot ".venv"
$venvPython = Join-Path $venvPath "Scripts\python.exe"

function Write-Info($msg) { Write-Host "[info] $msg" -ForegroundColor Cyan }
function Write-ErrorAndExit($msg) { Write-Host "[error] $msg" -ForegroundColor Red; exit 1 }

if ($RecreateVenv -or -not (Test-Path $venvPython)) {
    if (Test-Path $venvPath) {
        Write-Info "Removing existing virtual environment at '$venvPath'"
        Remove-Item -Recurse -Force $venvPath -ErrorAction Stop
    }

    Write-Info "Creating virtual environment (.venv) using current Python '
$(Get-Command python | Select-Object -ExpandProperty Source)'
"
    python -m venv .venv 2>&1 | Write-Host

    if (-not (Test-Path $venvPython)) {
        Write-ErrorAndExit "Failed to create virtual environment. Make sure 'python' is available in PATH."
    }

    Write-Info "Upgrading pip and installing requirements.txt"
    & $venvPython -m pip install --upgrade pip setuptools wheel | Write-Host
    & $venvPython -m pip install -r requirements.txt | Write-Host
} else {
    Write-Info "Using existing virtual environment at '$venvPath'"
}

if (-not (Test-Path $venvPython)) {
    Write-ErrorAndExit "Virtual environment Python not found at '$venvPython'"
}

Write-Info "Launching dashboard with venv Python ($venvPython)"
& $venvPython launch_dashboard.py
