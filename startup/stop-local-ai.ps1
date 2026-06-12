Write-Host "Stopping Local AI Environment..." -ForegroundColor Yellow

$logPath = "D:\AI\claude-local\logs"
$logFile = Join-Path $logPath "session_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"
Add-Content -Path $logFile -Value "Stopping local AI environment at $(Get-Date)"

Write-Host "Stopping Aider processes..." -ForegroundColor Cyan
Get-Process aider -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Stopping LiteLLM router..." -ForegroundColor Cyan
Get-Process litellm -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Stopping Ollama service..." -ForegroundColor Cyan
Get-Process ollama -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Local AI Environment Stopped." -ForegroundColor Green
