Write-Host "Backing up workspace..." -ForegroundColor Cyan

$workspacePath = "D:\AI\claude-local\workspace"
$backupDir = "D:\AI\claude-local\backups"
$dateStr = Get-Date -Format "yyyyMMdd_HHmmss"
$backupFile = Join-Path $backupDir "workspace_backup_$dateStr.zip"

Compress-Archive -Path $workspacePath -DestinationPath $backupFile -Force

Write-Host "Backup completed: $backupFile" -ForegroundColor Green
