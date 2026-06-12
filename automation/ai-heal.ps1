param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "=========================================================" -ForegroundColor Magenta
Write-Host " Antigravity AI Orchestrator: Self-Healing Engine " -ForegroundColor Magenta
Write-Host "=========================================================" -ForegroundColor Magenta

Write-Host "[!] Initiating Self-Healing Protocol..." -ForegroundColor Yellow
Start-Sleep -Seconds 1

Write-Host "[+] Scanning project for exceptions, broken dependencies, and failing tests..." -ForegroundColor Green

$agentPrompt = "You are the Antigravity Self-Healing Agent. Analyze the codebase, stack traces, and logs. Autonomously rewrite problematic code, reinstall broken dependencies, repair environment issues, and test your fixes until the project is stable. Summarize the applied fixes."
if ($prompt) { $agentPrompt += " Focus on this specific issue: $prompt" }

& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

Write-Host "[✓] Self-healing sequence completed." -ForegroundColor Green
Write-Host "=========================================================" -ForegroundColor Cyan

