param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Architecture Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

$agentPrompt = "You are the Autonomous Architecture Agent. Generate architecture diagrams, refactor system design, and maintain architectural memory. Document structural decisions and create a high-level summary of the repository structure."
if ($prompt) { $agentPrompt += " Architecture Request: $prompt" }

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

