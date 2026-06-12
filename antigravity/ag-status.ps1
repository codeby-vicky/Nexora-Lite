# ag-status.ps1
Write-Host "--- AI Environment Status ---" -ForegroundColor Cyan

# Check Ollama
$ollama = Get-Process -Name "ollama" -ErrorAction SilentlyContinue
if ($ollama) {
    Write-Host "Ollama Service: RUNNING" -ForegroundColor Green
    $models = ollama list
    Write-Host "`nInstalled Models:"
    Write-Host $models
} else {
    Write-Host "Ollama Service: STOPPED" -ForegroundColor Red
}

# Check Claude Code
$claude = Get-Command "claude" -ErrorAction SilentlyContinue
if ($claude) {
    Write-Host "`nClaude Code CLI: INSTALLED" -ForegroundColor Green
} else {
    Write-Host "`nClaude Code CLI: NOT FOUND" -ForegroundColor Red
}
