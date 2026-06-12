# start-ai.ps1
# Automatically launch Ollama, initialize Claude Code, preload Qwen model, attach workspace, and restore latest active session

Write-Host "Starting Local AI Development Environment..." -ForegroundColor Cyan

# 1. Start Ollama Service in background if not running
$ollamaProcess = Get-Process -Name "ollama" -ErrorAction SilentlyContinue
if (-not $ollamaProcess) {
    Start-Process -FilePath "ollama" -ArgumentList "serve" -WindowStyle Hidden
    Write-Host "Ollama service started." -ForegroundColor Green
    Start-Sleep -Seconds 3
} else {
    Write-Host "Ollama service is already running." -ForegroundColor Green
}

# 2. Preload Qwen model into memory
Write-Host "Preloading Qwen2.5-Coder model..." -ForegroundColor Yellow
try {
    Invoke-RestMethod -Uri "http://localhost:11434/api/generate" -Method Post -Body '{"model":"qwen2.5-coder:14b", "keep_alive": -1}' -ErrorAction SilentlyContinue | Out-Null
    Write-Host "Model preloaded successfully." -ForegroundColor Green
} catch {
    Write-Host "Failed to preload model. Is Ollama fully initialized?" -ForegroundColor Red
}

# 3. Apply Environment Variables for Claude Code
$env:ANTHROPIC_BASE_URL="http://localhost:11434"
$env:ANTHROPIC_AUTH_TOKEN="ollama"
$env:ANTHROPIC_API_KEY="local"
$env:OLLAMA_KEEP_ALIVE="-1"

# 4. Attach Workspace and Initialize Project Context
$workspacePath = "D:\AI\claude-local\workspace"
if (-not (Test-Path $workspacePath)) {
    New-Item -ItemType Directory -Path $workspacePath -Force | Out-Null
}
Set-Location -Path $workspacePath

Write-Host "Entering Workspace: $workspacePath" -ForegroundColor Cyan

# 5. Restore previous session memory (Claude Code --continue handles this for the current directory)
Write-Host "Launching Claude Code Terminal..." -ForegroundColor Green
claude --continue
