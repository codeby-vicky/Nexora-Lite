# ag-backup.ps1
# Backup workspace and memory
Write-Host "Backing up AI Workspace and Memory..." -ForegroundColor Cyan

$dateStr = Get-Date -Format "yyyyMMdd_HHmmss"
$backupDir = "D:\AI\claude-local\backups\backup_$dateStr"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

if (Test-Path "D:\AI\claude-local\workspace") {
    Copy-Item -Path "D:\AI\claude-local\workspace" -Destination "$backupDir\workspace" -Recurse -Force
}
if (Test-Path "D:\AI\claude-local\memory") {
    Copy-Item -Path "D:\AI\claude-local\memory" -Destination "$backupDir\memory" -Recurse -Force
}

Write-Host "Backup completed at: $backupDir" -ForegroundColor Green
