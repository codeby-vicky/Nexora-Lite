. "D:\AI\automation\ai-runtime.ps1"
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host " AI System Cleanup " -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

Write-Host "Cleaning up memory, logs, temp files..." -ForegroundColor Yellow

$tempPath = "D:\AI\claude-local\temp"
$logPath = "D:\AI\claude-local\logs"

if (Test-Path $tempPath) {
    Remove-Item "$tempPath\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Cleared temp files." -ForegroundColor Green
}

# Keep only the last 5 logs
if (Test-Path $logPath) {
    $logs = Get-ChildItem -Path $logPath -File | Sort-Object LastWriteTime -Descending
    if ($logs.Count -gt 5) {
        $logs[5..($logs.Count - 1)] | Remove-Item -Force
        Write-Host "Cleared old logs, keeping the latest 5." -ForegroundColor Green
    }
}

Write-Host "System cleanup complete." -ForegroundColor Green

