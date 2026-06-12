# ============================================================
# Full AI Stack Launcher
# D:\AI\Scripts\full_ai_stack.ps1
# ============================================================
# Starts entire AI development environment:
#   1. Ollama service + model validation
#   2. LiteLLM API translation proxy
#   3. VS Code with workspace
#   4. Claude Code CLI
# ============================================================

param(
    [string]$Workspace = "D:\AI\Workspace",
    [switch]$SkipVSCode,
    [switch]$SkipClaude
)

$logFile = "D:\AI\Logs\full_stack_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] [$Level] $Message"
    Write-Host $entry -ForegroundColor $(switch($Level) { "ERROR" { "Red" } "WARN" { "Yellow" } "OK" { "Green" } default { "White" } })
    Add-Content -Path $logFile -Value $entry
}

# ============================================================
# Header
# ============================================================
Write-Host ""
Write-Host "  ╔══════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "  ║       LOCAL AI CODING STACK v1.0             ║" -ForegroundColor Cyan
Write-Host "  ║  Ollama + Qwen + LiteLLM + Claude Code      ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

Write-Log "=== Full AI Stack Startup ==="
Write-Log "Workspace: $Workspace"
Write-Log "System: $env:COMPUTERNAME"

$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB, 1)
Write-Log "RAM: ${ramGB}GB"

# ============================================================
# STEP 1: Start Ollama
# ============================================================
Write-Log "--- Step 1: Ollama Service ---"

$ollamaRunning = $false
try {
    $response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 3 -ErrorAction Stop
    $ollamaRunning = $true
    Write-Log "Ollama already running with $($response.models.Count) models" "OK"
} catch {
    Write-Log "Starting Ollama..."
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 5
    
    $maxRetries = 10
    for ($i = 0; $i -lt $maxRetries; $i++) {
        try {
            Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 3 -ErrorAction Stop | Out-Null
            $ollamaRunning = $true
            Write-Log "Ollama started successfully" "OK"
            break
        } catch {
            Start-Sleep -Seconds 2
        }
    }
}

if (-not $ollamaRunning) {
    Write-Log "CRITICAL: Cannot start Ollama!" "ERROR"
    exit 1
}

# Validate models
$models = (ollama list 2>&1) -join "`n"
$requiredModels = @(
    @{ Name = "qwen2.5-coder:14b"; Role = "Primary Coder" },
    @{ Name = "qwen3:8b"; Role = "Secondary/Fast" }
)

foreach ($model in $requiredModels) {
    if ($models -match $model.Name.Split(":")[0]) {
        Write-Log "  [OK] $($model.Name) ($($model.Role))" "OK"
    } else {
        Write-Log "  [MISSING] $($model.Name) - pulling now..." "WARN"
        ollama pull $model.Name 2>&1 | Out-Null
    }
}

# ============================================================
# STEP 2: Start LiteLLM Proxy
# ============================================================
Write-Log "--- Step 2: LiteLLM Proxy ---"

$litellmReady = $false
try {
    Invoke-RestMethod -Uri "http://localhost:4000/health" -TimeoutSec 3 -ErrorAction Stop | Out-Null
    $litellmReady = $true
    Write-Log "LiteLLM proxy already running" "OK"
} catch {
    Write-Log "Starting LiteLLM proxy..."
    Start-Process python -ArgumentList "-m", "litellm", "--config", "D:\AI\Scripts\litellm_config.yaml", "--port", "4000", "--host", "0.0.0.0" -WindowStyle Minimized
    
    for ($i = 0; $i -lt 15; $i++) {
        Start-Sleep -Seconds 2
        try {
            Invoke-RestMethod -Uri "http://localhost:4000/health" -TimeoutSec 3 -ErrorAction Stop | Out-Null
            $litellmReady = $true
            Write-Log "LiteLLM proxy started" "OK"
            break
        } catch {}
    }
}

if (-not $litellmReady) {
    Write-Log "LiteLLM may still be starting. Will proceed..." "WARN"
}

# ============================================================
# STEP 3: Set Environment Variables
# ============================================================
Write-Log "--- Step 3: Environment Configuration ---"

$env:ANTHROPIC_BASE_URL = "http://localhost:4000"
$env:ANTHROPIC_API_KEY = "sk-local-ai-key"
$env:OLLAMA_NUM_PARALLEL = "1"
$env:OLLAMA_MAX_LOADED_MODELS = "1"
$env:DISABLE_AUTOUPDATE = "1"

Write-Log "Environment variables set" "OK"

# ============================================================
# STEP 4: Launch VS Code
# ============================================================
if (-not $SkipVSCode) {
    Write-Log "--- Step 4: VS Code ---"
    
    if (-not (Test-Path $Workspace)) {
        New-Item -ItemType Directory -Force -Path $Workspace | Out-Null
    }
    
    $vscodePath = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
    if (Test-Path $vscodePath) {
        Start-Process $vscodePath -ArgumentList $Workspace
        Write-Log "VS Code launched with workspace: $Workspace" "OK"
    } else {
        Write-Log "VS Code not found at expected path" "WARN"
    }
}

# ============================================================
# STEP 5: Launch Claude Code
# ============================================================
if (-not $SkipClaude) {
    Write-Log "--- Step 5: Claude Code ---"
    Write-Log "Ready to launch Claude Code" "OK"
}

# ============================================================
# Summary
# ============================================================
Write-Host ""
Write-Host "  ╔══════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "  ║         AI STACK READY                       ║" -ForegroundColor Green
Write-Host "  ╠══════════════════════════════════════════════╣" -ForegroundColor Green
Write-Host "  ║  Ollama:   http://localhost:11434            ║" -ForegroundColor Green
Write-Host "  ║  LiteLLM:  http://localhost:4000             ║" -ForegroundColor Green
Write-Host "  ║  Model:    qwen2.5-coder:14b                 ║" -ForegroundColor Green
Write-Host "  ║  Workspace: $Workspace" -ForegroundColor Green
Write-Host "  ╚══════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Log "=== Stack startup complete ==="
Write-Log "Log saved to: $logFile"

if (-not $SkipClaude) {
    Write-Host "Launching Claude Code..." -ForegroundColor Cyan
    Set-Location $Workspace
    claude
}
