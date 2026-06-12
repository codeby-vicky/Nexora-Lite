Write-Host "Updating Local Qwen Models..." -ForegroundColor Cyan

$models = @(
    "qwen2.5-coder:14b",
    "qwen2.5-coder:32b",
    "qwen3:14b",
    "qwen3:32b",
    "qwen2.5-coder:7b"
)

# Ensure Ollama is running
$ollamaProcess = Get-Process ollama -ErrorAction SilentlyContinue
if (-not $ollamaProcess) {
    Write-Host "Starting Ollama to download models..." -ForegroundColor Yellow
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
    Start-Sleep -Seconds 3
}

foreach ($model in $models) {
    Write-Host "Pulling model $model ..." -ForegroundColor Yellow
    ollama pull $model
}

Write-Host "Model update complete." -ForegroundColor Green
