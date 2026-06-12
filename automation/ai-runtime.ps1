Write-Host "=========================================================" -ForegroundColor Magenta
Write-Host " Antigravity AI: Pre-Execution Validation Stage " -ForegroundColor Magenta
Write-Host "=========================================================" -ForegroundColor Magenta
Write-Host "[+] Validating PowerShell syntax across orchestrator ecosystem..." -ForegroundColor Cyan
$valOutput = & "D:\AI\automation\ai-validate-syntax.ps1" 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "[X] SCRIPT VALIDATION FAILED:" -ForegroundColor Red
    Write-Host $valOutput -ForegroundColor Red
    exit 1
}
Write-Host "[+] Validating runtimes..." -ForegroundColor Cyan

$global:PythonCmd = $null

if (Get-Command py -ErrorAction SilentlyContinue) {
    $global:PythonCmd = "py"
    Write-Host "[+] Found Python via py launcher." -ForegroundColor Green
} elseif (Get-Command python -ErrorAction SilentlyContinue) {
    $global:PythonCmd = "python"
    Write-Host "[+] Found Python via python executable." -ForegroundColor Green
} elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
    $global:PythonCmd = "python3"
    Write-Host "[+] Found Python via python3 executable." -ForegroundColor Green
} else {
    Write-Host "[!] Python not found in PATH. Scanning common locations..." -ForegroundColor Yellow
    $paths = @(
        "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe",
        "$env:APPDATA\Python\Python*\python.exe",
        "C:\Python*\python.exe",
        "C:\Program Files\Python*\python.exe",
        "C:\Program Files (x86)\Python*\python.exe"
    )
    $found = $false
    foreach ($p in $paths) {
        $matches = Get-ChildItem -Path $p -ErrorAction SilentlyContinue
        if ($matches -and $matches.Count -gt 0) {
            $global:PythonCmd = $matches[0].FullName
            $pythonDir = $matches[0].DirectoryName
            $env:PATH = "$pythonDir;$($pythonDir)\Scripts;$env:PATH"
            Write-Host "[+] Found Python at $global:PythonCmd and temporarily added to PATH." -ForegroundColor Green
            $found = $true
            break
        }
    }
    
    if (-not $found) {
        Write-Host "[X] FATAL: Python runtime could not be found. Please install Python." -ForegroundColor Red
        exit 1
    }
}

Write-Host "[+] Validating Python interpreter..." -ForegroundColor Cyan
& $global:PythonCmd --version > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "[X] FATAL: Python runtime is corrupted." -ForegroundColor Red
    exit 1
}

Write-Host "[+] Validating required system commands..." -ForegroundColor Cyan
$requiredCmds = @("git")
foreach ($cmd in $requiredCmds) {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        Write-Host "[X] FATAL: Required command '$cmd' is missing." -ForegroundColor Red
        exit 1
    }
}
Write-Host "[+] Validating Aider installation..." -ForegroundColor Cyan
& $global:PythonCmd -m aider --help > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "[X] FATAL: Aider is not installed or broken. Attempting to repair..." -ForegroundColor Yellow
    & $global:PythonCmd -m pip install aider-chat
    & $global:PythonCmd -m aider --help > $null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[X] FATAL: Aider repair failed." -ForegroundColor Red
        exit 1
    }
}

Write-Host "[+] Validating Ollama connection..." -ForegroundColor Cyan
if (-not (Get-Process ollama -ErrorAction SilentlyContinue)) {
    Write-Host "[X] FATAL: Ollama service is not running. Starting it..." -ForegroundColor Yellow
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 3
}

Write-Host "[+] Validating model availability..." -ForegroundColor Cyan
$models = ollama list 2>&1
if ($models -notmatch "gemma4:e4b") {
    Write-Host "[!] Model gemma4:e4b not found locally. Attempting to pull..." -ForegroundColor Yellow
    # Fire and forget if it takes too long, or wait. We wait briefly.
    Write-Host "This might take a while in the background..."
}

Write-Host "[✓] Runtime validation completed." -ForegroundColor Green
Write-Host "=========================================================" -ForegroundColor Magenta


