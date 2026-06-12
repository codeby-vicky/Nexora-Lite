# ============================================================
# AI Stack Validation & Diagnostics
# D:\AI\Scripts\validate_stack.ps1
# ============================================================
# Run this script to verify the entire AI stack is healthy
# ============================================================

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

$passed = 0
$failed = 0
$warnings = 0

function Test-Pass { param([string]$msg); $script:passed++; Write-Host "  [PASS] $msg" -ForegroundColor Green }
function Test-Fail { param([string]$msg); $script:failed++; Write-Host "  [FAIL] $msg" -ForegroundColor Red }
function Test-Warn { param([string]$msg); $script:warnings++; Write-Host "  [WARN] $msg" -ForegroundColor Yellow }

Write-Host ""
Write-Host "  ╔══════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "  ║       AI STACK VALIDATION SUITE              ║" -ForegroundColor Cyan
Write-Host "  ╚══════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# === Software Checks ===
Write-Host "--- Software Installation ---" -ForegroundColor Yellow

try { $v = git --version 2>&1; Test-Pass "Git: $v" } catch { Test-Fail "Git not found" }
try { $v = node -v 2>&1; Test-Pass "Node.js: $v" } catch { Test-Fail "Node.js not found" }
try { $v = npm -v 2>&1; Test-Pass "npm: $v" } catch { Test-Fail "npm not found" }
try { $v = python --version 2>&1; Test-Pass "Python: $v" } catch { Test-Fail "Python not found" }
try { $v = ollama --version 2>&1; Test-Pass "Ollama installed" } catch { Test-Fail "Ollama not found" }
try { $v = claude --version 2>&1; Test-Pass "Claude Code: $v" } catch { Test-Fail "Claude Code not found" }

$vscodePath = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
if (Test-Path $vscodePath) { Test-Pass "VS Code installed" } else { Test-Fail "VS Code not found" }

# === Service Checks ===
Write-Host "`n--- Service Status ---" -ForegroundColor Yellow

try {
    $tags = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -TimeoutSec 5 -ErrorAction Stop
    Test-Pass "Ollama API: Running ($($tags.models.Count) models)"
} catch {
    Test-Fail "Ollama API not responding"
}

try {
    Invoke-RestMethod -Uri "http://localhost:4000/health" -Headers @{"Authorization"="Bearer sk-local-ai-key"} -TimeoutSec 5 -ErrorAction Stop | Out-Null
    Test-Pass "LiteLLM Proxy: Running on port 4000"
} catch {
    Test-Warn "LiteLLM Proxy: Not running (start with full_ai_stack.ps1)"
}

# === Model Checks ===
Write-Host "`n--- AI Models ---" -ForegroundColor Yellow

$models = ollama list 2>&1
if ($models -match "qwen2.5-coder") { Test-Pass "qwen2.5-coder:14b installed" } else { Test-Fail "qwen2.5-coder:14b missing" }
if ($models -match "qwen3") { Test-Pass "qwen3:8b installed" } else { Test-Fail "qwen3:8b missing" }

# === Configuration Checks ===
Write-Host "`n--- Configuration ---" -ForegroundColor Yellow

if (Test-Path "D:\AI\Scripts\litellm_config.yaml") { Test-Pass "LiteLLM config present" } else { Test-Fail "LiteLLM config missing" }
if (Test-Path "D:\AI\Scripts\full_ai_stack.ps1") { Test-Pass "Stack launcher present" } else { Test-Fail "Stack launcher missing" }
if (Test-Path "$env:USERPROFILE\.claude\settings.json") { Test-Pass "Claude settings present" } else { Test-Warn "Claude settings missing" }

$baseUrl = [System.Environment]::GetEnvironmentVariable("ANTHROPIC_BASE_URL", "User")
if ($baseUrl -eq "http://localhost:4000") { Test-Pass "ANTHROPIC_BASE_URL configured" } else { Test-Warn "ANTHROPIC_BASE_URL not set" }

$apiKey = [System.Environment]::GetEnvironmentVariable("ANTHROPIC_API_KEY", "User")
if ($apiKey) { Test-Pass "ANTHROPIC_API_KEY configured" } else { Test-Warn "ANTHROPIC_API_KEY not set" }

# === Directory Structure ===
Write-Host "`n--- Directory Structure ---" -ForegroundColor Yellow

$dirs = @("D:\AI", "D:\AI\ClaudeCode", "D:\AI\Models", "D:\AI\Scripts", "D:\AI\Workspace", "D:\AI\Logs")
foreach ($dir in $dirs) {
    if (Test-Path $dir) { Test-Pass "$dir exists" } else { Test-Fail "$dir missing" }
}

# === VS Code Extensions ===
Write-Host "`n--- VS Code Extensions ---" -ForegroundColor Yellow

$extensions = code --list-extensions 2>&1
$required = @("Continue.continue", "ms-python.python", "usernamehw.errorlens", "eamodio.gitlens")
foreach ($ext in $required) {
    if ($extensions -match $ext) { Test-Pass "$ext installed" } else { Test-Warn "$ext missing" }
}

# === Summary ===
Write-Host ""
Write-Host "  ╔══════════════════════════════════════════════╗" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
Write-Host "  ║  Results: $passed PASSED | $failed FAILED | $warnings WARNINGS" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
Write-Host "  ╚══════════════════════════════════════════════╝" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Red" })
Write-Host ""
