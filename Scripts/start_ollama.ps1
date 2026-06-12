# ============================================================
# Start Ollama Service
# D:\AI\Scripts\start_ollama.ps1
# ============================================================
# Starts Ollama, validates model availability, logs status
# ============================================================

$logFile = "D:\AI\Logs\ollama_startup_$(Get-Date -Format 'yyyyMMdd_HHmmss').log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] $Message"
    Write-Host $entry
    Add-Content -Path $logFile -Value $entry
}

Write-Log "=== Ollama Startup Script ==="
Write-Log "System: $env:COMPUTERNAME | RAM: $([math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB, 1))GB"

# Check if Ollama is already running
$ollamaProcess = Get-Process ollama -ErrorAction SilentlyContinue
if ($ollamaProcess) {
    Write-Log "Ollama is already running (PID: $($ollamaProcess.Id))"
} else {
    Write-Log "Starting Ollama service..."
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 5
    
    $ollamaProcess = Get-Process ollama -ErrorAction SilentlyContinue
    if ($ollamaProcess) {
        Write-Log "Ollama started successfully (PID: $($ollamaProcess.Id))"
    } else {
        Write-Log "ERROR: Failed to start Ollama!"
        exit 1
    }
}

# Wait for API to be ready
Write-Log "Waiting for Ollama API..."
$maxRetries = 15
$retry = 0
while ($retry -lt $maxRetries) {
    try {
        $response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 3 -ErrorAction Stop
        Write-Log "Ollama API is ready!"
        break
    } catch {
        $retry++
        if ($retry -ge $maxRetries) {
            Write-Log "ERROR: Ollama API not responding after $maxRetries attempts"
            exit 1
        }
        Start-Sleep -Seconds 2
    }
}

# Validate model availability
Write-Log "Checking installed models..."
$models = ollama list 2>&1
Write-Log "$models"

$requiredModels = @("qwen2.5-coder:14b", "qwen3:8b")
foreach ($model in $requiredModels) {
    if ($models -match $model.Replace(":", "")) {
        Write-Log "  [OK] $model is available"
    } else {
        Write-Log "  [WARN] $model not found - pulling..."
        ollama pull $model 2>&1 | ForEach-Object { Write-Log "  $_" }
    }
}

# Set performance environment variables
$env:OLLAMA_NUM_PARALLEL = "1"
$env:OLLAMA_MAX_LOADED_MODELS = "1"

Write-Log "=== Ollama Ready ==="
Write-Log "API: http://localhost:11434"
Write-Log "Models loaded. System ready for inference."
