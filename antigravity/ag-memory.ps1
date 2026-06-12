# ag-memory.ps1
# Show session memory
Write-Host "--- AI Session Memory ---" -ForegroundColor Cyan

$memoryPath = "D:\AI\claude-local\memory"
if (Test-Path $memoryPath) {
    Get-ChildItem -Path $memoryPath | Select-Object Name, LastWriteTime, Length
    Write-Host "Memory is stored in: $memoryPath"
} else {
    Write-Host "No memory folder found." -ForegroundColor Red
}
