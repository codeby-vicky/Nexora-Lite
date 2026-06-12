# ag-update.ps1
Write-Host "Updating AI Dev Environment..." -ForegroundColor Cyan

# Update Claude Code
Write-Host "Updating Claude Code CLI..." -ForegroundColor Yellow
npm install -g @anthropic-ai/claude-code

# Update Models
& "D:\AI\startup\update-models.ps1"
