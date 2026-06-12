param(
    [switch]$AutoRepair
)

Write-Host "=========================================================" -ForegroundColor Magenta
Write-Host " Antigravity AI: Syntax Validation Engine " -ForegroundColor Magenta
Write-Host "=========================================================" -ForegroundColor Magenta

$scripts = Get-ChildItem -Path "D:\AI\automation\*.ps1"
$startupScripts = Get-ChildItem -Path "D:\AI\startup\*.ps1"
$allScripts = $scripts + $startupScripts

$hasErrors = $false

foreach ($script in $allScripts) {
    if ($script.Name -eq "ai-validate-syntax.ps1") { continue }
    
    $parseErrors = $null
    $tokens = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$parseErrors)
    
    if ($parseErrors) {
        Write-Host "[!] Syntax error in $($script.Name):" -ForegroundColor Red
        foreach ($err in $parseErrors) {
            Write-Host "  - $($err.Message) at line $($err.Extent.StartLineNumber)" -ForegroundColor Red
        }
        $hasErrors = $true
        
        if ($AutoRepair) {
            Write-Host "    [+] Invoking Debugging Agent for Auto-Repair..." -ForegroundColor Yellow
            $errText = ($parseErrors | ForEach-Object { "$($_.Message) at line $($_.Extent.StartLineNumber)" }) -join "`n"
            $prompt = "The PowerShell script $($script.FullName) has parser syntax errors:`n$errText`n`nPlease analyze the PowerShell code, repair the syntax error (such as malformed elseif, invalid operators, missing braces), and save the file."
            python -m aider --model ollama/gemma4:latest --message $prompt --yes-always
        }
    }
}

if ($hasErrors) {
    if (-not $AutoRepair) {
        Write-Host "`n[X] Syntax validation failed. Run with -AutoRepair to fix." -ForegroundColor Red
    } else {
        Write-Host "`n[!] Auto-repair executed. Rerun validation to confirm." -ForegroundColor Yellow
    }
    exit 1
} else {
    Write-Host "`n[✓] All orchestration scripts passed PowerShell AST syntax validation." -ForegroundColor Green
    exit 0
}
