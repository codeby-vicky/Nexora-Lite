param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Memory & Documentation Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

$agentPrompt = "You are the Autonomous Memory Agent. Update the repository history, summarize previous fixes, document dependency graphs, and record debugging history into D:\AI\claude-local\memory. Analyze the project to produce persistent context for future sessions."
if ($prompt) { $agentPrompt += " Instructions: $prompt" }

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

