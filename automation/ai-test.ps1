param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Autonomous Testing Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

$agentPrompt = "You are the Autonomous Testing Agent. Detect the testing framework in the current project (pytest, Jest, JUnit, etc.). Execute the tests, analyze any failures, and attempt self-healing by modifying the code to fix the tests. Summarize your actions and generate a debugging report."
if ($prompt) { $agentPrompt += " Additional context: $prompt" }

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

