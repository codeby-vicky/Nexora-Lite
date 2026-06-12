# ag-model.ps1
param (
    [string]$modelName
)

if (-not $modelName) {
    Write-Host "Please specify a model name to switch to. E.g., ag-model qwen2.5-coder:14b" -ForegroundColor Red
    exit
}

Write-Host "Switching default model to $modelName..." -ForegroundColor Cyan
ollama pull $modelName

# Map to standard aliases
ollama cp $modelName claude-3-5-sonnet-20241022
ollama cp $modelName claude-3-7-sonnet-20250219
ollama cp $modelName claude-3-haiku-20240307
ollama cp $modelName claude-3-5-haiku-20241022

Write-Host "Model $modelName is now the default for Claude Code." -ForegroundColor Green
