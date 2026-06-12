Write-Host "Restarting Local AI Environment..." -ForegroundColor Yellow
& "D:\AI\startup\stop-local-ai.ps1"
Start-Sleep -Seconds 3
& "D:\AI\startup\start-local-ai.ps1"
