param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Autonomous Debugging Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

$agentPrompt = "You are the Autonomous Debugging Agent. Analyze the current codebase for bugs, review the latest logs or stack traces, propose fixes, and autonomously edit the files to repair the issues. Maintain rollback checkpoints and create a debugging summary."
if ($prompt) { $agentPrompt += " Focus your debugging on this issue: $prompt" }

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

