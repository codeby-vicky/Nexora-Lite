# ag-clean.ps1
# Clean up temp files
Write-Host "Cleaning AI Temp Files..." -ForegroundColor Cyan

$tempDir = "D:\AI\claude-local\temp"
if (Test-Path $tempDir) {
    Remove-Item -Path "$tempDir\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Temp files cleared." -ForegroundColor Green
} else {
    Write-Host "Temp directory not found." -ForegroundColor Yellow
}
