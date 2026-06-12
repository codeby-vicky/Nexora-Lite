$ErrorActionPreference = "Stop"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "   Autonomous AI Engineering Environment   " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$workspacePath = "D:\AI\claude-local\workspace"
$logPath = "D:\AI\claude-local\logs"
$memoryPath = "D:\AI\claude-local\memory"
$configPath = "D:\AI\claude-local\configs\litellm.yaml"
$logFile = Join-Path $logPath "session_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

Add-Content -Path $logFile -Value "Starting autonomous AI environment at $(Get-Date)"

$ollamaProcess = Get-Process ollama -ErrorAction SilentlyContinue
if (-not $ollamaProcess) {
    Write-Host "[*] Starting Ollama runtime service..." -ForegroundColor Yellow
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 3
}

$model = "gemma4:latest"
Write-Host "[*] Preloading model $model (Autonomous Core)..." -ForegroundColor Yellow
Start-Process ollama -ArgumentList "run $model `"`"" -WindowStyle Hidden

$litellmProcess = Get-Process litellm -ErrorAction SilentlyContinue
if (-not $litellmProcess) {
    Write-Host "[*] Starting LiteLLM router..." -ForegroundColor Yellow
    Start-Process litellm -ArgumentList "--config $configPath" -WindowStyle Hidden
    Start-Sleep -Seconds 2
}

$sessionContextFile = Join-Path $memoryPath "latest_session_context.txt"
if (Test-Path $sessionContextFile) {
    Write-Host "[*] Restoring project memory..." -ForegroundColor Yellow
    Get-Content $sessionContextFile | Write-Host -ForegroundColor DarkGray
}

Set-Location $workspacePath

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "   System Ready! Launching Aider...       " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

python -m aider --model ollama/$model
