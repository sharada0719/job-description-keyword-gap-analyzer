$ErrorActionPreference = "Stop"

$backendPath = Join-Path $PSScriptRoot "backend"
$frontendPath = Join-Path $PSScriptRoot "frontend"
$backendEntryPoint = Join-Path $backendPath "app\main.py"
$frontendPackage = Join-Path $frontendPath "package.json"

if (-not (Test-Path $backendEntryPoint)) {
    throw "Backend entry point not found: $backendEntryPoint"
}
if (-not (Test-Path $frontendPackage)) {
    throw "Frontend package file not found: $frontendPackage"
}

$python = Join-Path $backendPath ".venv\Scripts\python.exe"
if (-not (Test-Path $python)) {
    $pythonCommand = Get-Command python -ErrorAction SilentlyContinue
    if (-not $pythonCommand) {
        throw "Python was not found. Create backend\.venv or install Python and add it to PATH."
    }
    $python = $pythonCommand.Source
}

if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
    throw "npm was not found. Install Node.js and ensure npm is on PATH."
}

function Start-DevWindow {
    param(
        [string]$WorkingDirectory,
        [string]$Command
    )

    $encodedCommand = [Convert]::ToBase64String(
        [Text.Encoding]::Unicode.GetBytes($Command)
    )
    Start-Process -FilePath "powershell.exe" `
        -WorkingDirectory $WorkingDirectory `
        -ArgumentList @("-NoExit", "-EncodedCommand", $encodedCommand)
}

# Whitespace overrides DATABASE_URL in .env; Settings strips it and selects local SQLite.
Start-DevWindow -WorkingDirectory $backendPath `
    -Command "`$ErrorActionPreference = 'Stop'; `$env:DATABASE_URL = ' '; `$env:SQLITE_PATH = './jobgap.db'; & `"$python`" -m alembic upgrade head; if (`$LASTEXITCODE -ne 0) { throw 'SQLite database migration failed; backend was not started.' }; & `"$python`" -m uvicorn app.main:app --reload --port 8000"
Start-DevWindow -WorkingDirectory $frontendPath `
    -Command "npm.cmd run dev"

Write-Host "Backend:  http://localhost:8000"
Write-Host "Frontend: http://localhost:5173"
Write-Host "Backend database: local SQLite (backend\jobgap.db); the .env DATABASE_URL is overridden for this development run."
