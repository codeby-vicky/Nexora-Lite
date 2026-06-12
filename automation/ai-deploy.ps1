param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "=========================================================" -ForegroundColor Magenta
Write-Host " Antigravity AI Orchestrator: Deployment Engine " -ForegroundColor Magenta
Write-Host "=========================================================" -ForegroundColor Magenta

Write-Host "[+] Preparing project for deployment..." -ForegroundColor Yellow

$agentPrompt = "You are the Deployment Agent. Review the project for production-readiness. Create Dockerfiles, CI/CD scripts, or deployment configurations for the requested target. Produce deployment instructions."
if ($prompt) { $agentPrompt += " Target: $prompt" }

& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

Write-Host "[✓] Deployment preparation complete." -ForegroundColor Green
Write-Host "=========================================================" -ForegroundColor Cyan

