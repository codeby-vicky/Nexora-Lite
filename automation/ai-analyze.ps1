param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Dependency & Analysis Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

$agentPrompt = "You are the Autonomous Analysis and Dependency Agent. Detect frameworks, scan for missing or incompatible dependencies, validate package integrity, and repair environments. Use tools like pip, npm, yarn, Maven, Gradle, or Poetry automatically based on the project."
if ($prompt) { $agentPrompt += " Focus on: $prompt" }

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

