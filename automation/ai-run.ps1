param(
    [Parameter(Mandatory=$false, ValueFromRemainingArguments=$true)]
    [string[]]$argsArray
)
. "D:\AI\automation\ai-runtime.ps1"
$prompt = $argsArray -join ' '

Write-Host "=========================================================" -ForegroundColor Magenta
Write-Host " Antigravity AI: Real Autonomous Execution Engine " -ForegroundColor Magenta
Write-Host "=========================================================" -ForegroundColor Magenta

$maxRetries = 3
$isStable = $false

for ($i = 1; $i -le $maxRetries; $i++) {
    Write-Host "`n--- App Execution Loop: Attempt $i ---" -ForegroundColor Cyan
    $runError = $null

    if (Test-Path "package.json") {
        $pkg = Get-Content package.json | ConvertFrom-Json
        if ($pkg.scripts -and $pkg.scripts.start) {
            Write-Host "[*] Starting Node application..."
            $process = Start-Process npm -ArgumentList "start" -PassThru -WindowStyle Hidden
            Start-Sleep -Seconds 5
            if ($process.HasExited) {
                $runError = "Application crashed immediately after startup."
            } else {
                Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
            }
        }
    } elseif (Test-Path "app.py") {
        Write-Host "[*] Starting Python application..."
        $pythonExec = if (Test-Path ".\.venv\Scripts\python.exe") { ".\.venv\Scripts\python.exe" } else { $global:PythonCmd }
        $process = Start-Process $pythonExec -ArgumentList "app.py" -PassThru -WindowStyle Hidden
        Start-Sleep -Seconds 5
        if ($process.HasExited) {
            $runError = "app.py crashed immediately after startup."
        } else {
            Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
        }
    } elseif (Test-Path "main.py") {
        Write-Host "[*] Starting Python application..."
        $pythonExec = if (Test-Path ".\.venv\Scripts\python.exe") { ".\.venv\Scripts\python.exe" } else { $global:PythonCmd }
        $process = Start-Process $pythonExec -ArgumentList "main.py" -PassThru -WindowStyle Hidden
        Start-Sleep -Seconds 5
        if ($process.HasExited) {
            $runError = "main.py crashed immediately after startup."
        } else {
            Stop-Process -Id $process.Id -Force -ErrorAction SilentlyContinue
        }
    }

    if ($runError) {
        Write-Host "[!] Runtime error detected: $runError" -ForegroundColor Red
        $healPrompt = "The application crashed during startup: $runError. Analyze the code, find the runtime bug, and autonomously rewrite the files to fix it."
        & $global:PythonCmd -m aider --model ollama/gemma4:latest --message $healPrompt --yes-always
    } else {
        $isStable = $true
        break
    }
}

if ($isStable) {
    Write-Host "`n[✓] Real Runtime Validation Passed!" -ForegroundColor Green
    Write-Host "You can now safely execute the project manually." -ForegroundColor Cyan
} else {
    Write-Host "`n[X] Reached maximum self-healing retries. Project requires manual intervention." -ForegroundColor Red
}

