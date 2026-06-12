param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Refactoring & Fixing Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

$agentPrompt = "You are the Autonomous Refactoring Agent. Your job is to self-heal code, repair bugs autonomously, refactor legacy code, and resolve linter errors."
if ($prompt) { $agentPrompt += " Focus your fix on: $prompt" }

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

