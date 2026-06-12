param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '
if (-not $prompt) { 
    Write-Host "Usage: ai-bootstrap <description of project>" -ForegroundColor Yellow
    exit 
}

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host " Orchestrator: Project Bootstrapping Agent " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta
Write-Host "Target: $prompt" -ForegroundColor Cyan
Write-Host "Initializing Git, generating structure, resolving dependencies..." -ForegroundColor DarkGray

$agentPrompt = "You are the Autonomous Project Orchestrator Agent. Your task is to bootstrap a complete production-grade project based on the following request: '$prompt'. Automatically create the correct folder structure, identify necessary frameworks (e.g., Flask, React, Node, etc.), generate starter files, setup required environment/configuration files, write a basic test, and output the commands needed to install dependencies. Act autonomously."

Set-Location "D:\AI\claude-local\workspace"
& $global:PythonCmd -m aider --model ollama/gemma4:latest --message $agentPrompt --yes-always

