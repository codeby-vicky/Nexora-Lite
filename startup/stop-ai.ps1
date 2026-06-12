# stop-ai.ps1
# Automatically stop Ollama background processes
Write-Host "Stopping Local AI Development Environment..." -ForegroundColor Yellow

$ollamaProcess = Get-Process -Name "ollama" -ErrorAction SilentlyContinue
if ($ollamaProcess) {
    Stop-Process -Name "ollama" -Force
    Write-Host "Ollama service stopped." -ForegroundColor Green
} else {
    Write-Host "Ollama service is not running." -ForegroundColor Yellow
}
