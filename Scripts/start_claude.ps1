# ============================================================
# Start Claude Code with Local Ollama
# D:\AI\Scripts\start_claude.ps1
# ============================================================
# Launches LiteLLM proxy + Claude Code connected to local Ollama
# ============================================================

$logFile = "D:\AI\Logs\claude_startup_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] $Message"
    Write-Host $entry
    Add-Content -Path $logFile -Value $entry
}

Write-Log "=== Claude Code Startup ==="

# 1. Check Ollama is running
Write-Log "Checking Ollama service..."
try {
    $response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 5 -ErrorAction Stop
    Write-Log "Ollama is running with $($response.models.Count) models"
} catch {
    Write-Log "Ollama not running. Starting it..."
    & "D:\AI\Scripts\start_ollama.ps1"
    Start-Sleep -Seconds 3
}

# 2. Start LiteLLM proxy if not already running
$litellmProcess = Get-Process python* -ErrorAction SilentlyContinue | Where-Object {
    try { $_.CommandLine -like "*litellm*" } catch { $false }
}

if (-not $litellmProcess) {
    Write-Log "Starting LiteLLM proxy..."
    $litellmJob = Start-Process python -ArgumentList "-m", "litellm", "--config", "D:\AI\Scripts\litellm_config.yaml", "--port", "4000", "--host", "0.0.0.0" -WindowStyle Minimized -PassThru
    Write-Log "LiteLLM proxy starting (PID: $($litellmJob.Id))..."
    
    # Wait for LiteLLM to be ready
    $maxRetries = 20
    $retry = 0
    while ($retry -lt $maxRetries) {
        try {
            $check = Invoke-RestMethod -Uri "http://localhost:4000/health" -TimeoutSec 3 -ErrorAction Stop
            Write-Log "LiteLLM proxy is ready!"
            break
        } catch {
            $retry++
            if ($retry -ge $maxRetries) {
                Write-Log "WARNING: LiteLLM may still be starting up. Proceeding anyway..."
            }
            Start-Sleep -Seconds 2
        }
    }
} else {
    Write-Log "LiteLLM proxy already running"
}

# 3. Set environment variables for Claude Code
$env:ANTHROPIC_BASE_URL = "http://localhost:4000"
$env:ANTHROPIC_API_KEY = "sk-local-ai-key"
$env:DISABLE_AUTOUPDATE = "1"

Write-Log "Environment configured:"
Write-Log "  ANTHROPIC_BASE_URL = http://localhost:4000"
Write-Log "  ANTHROPIC_API_KEY = sk-local-ai-key (LiteLLM master key)"

# 4. Launch Claude Code
$workspace = $args[0]
if (-not $workspace) {
    $workspace = "D:\AI\Workspace"
}

Write-Log "Launching Claude Code in: $workspace"
Write-Log "=== Claude Code Ready ==="
Write-Log ""
Write-Log "Claude Code is now using local Qwen models via Ollama."
Write-Log "Primary model: qwen2.5-coder:14b (mapped to claude-sonnet-4-20250514)"
Write-Log "Secondary model: qwen3:8b (mapped to claude-3-haiku)"
Write-Log ""

Set-Location $workspace
claude
