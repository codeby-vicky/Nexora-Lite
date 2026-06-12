# restart-ai.ps1
# Restart the entire AI environment
Write-Host "Restarting AI Environment..." -ForegroundColor Cyan

& "D:\AI\startup\stop-ai.ps1"
Start-Sleep -Seconds 2
& "D:\AI\startup\start-ai.ps1"
