param()

$global:LearningDBPath = "D:\AI\claude-local\memory\learning_db.json"

if (-not (Test-Path "D:\AI\claude-local\memory")) {
    New-Item -ItemType Directory -Path "D:\AI\claude-local\memory" -Force | Out-Null
}

if (-not (Test-Path $global:LearningDBPath)) {
    $initialDB = @{
        FrameworkScores = @{
            "React" = @{ Successes = 1; Failures = 0; Score = 100 }
            "Flask" = @{ Successes = 1; Failures = 0; Score = 100 }
            "FastAPI" = @{ Successes = 1; Failures = 0; Score = 100 }
            "Electron" = @{ Successes = 1; Failures = 0; Score = 100 }
            "Node" = @{ Successes = 1; Failures = 0; Score = 100 }
            "Python" = @{ Successes = 1; Failures = 0; Score = 100 }
        }
        RepairStrategies = @{
            Successes = 0
            Failures = 0
            TotalRepairs = 0
        }
        GlobalMetrics = @{
            TotalProjects = 0
            TotalSuccess = 0
            TotalFailures = 0
        }
        RepairPatterns = @()
    }
    $initialDB | ConvertTo-Json -Depth 5 | Set-Content $global:LearningDBPath
}

function Get-AILearningContext {
    if (-not (Test-Path $global:LearningDBPath)) { return "Historical Framework Scores:`n- No data available`n" }
    $db = Get-Content $global:LearningDBPath | ConvertFrom-Json
    if ($null -eq $db -or $null -eq $db.FrameworkScores) { return "Historical Framework Scores:`n- No data available`n" }
    
    $context = "Historical Framework Scores:`n"
    foreach ($prop in $db.FrameworkScores.psobject.properties) {
        $name = $prop.Name
        $score = $prop.Value.Score
        $context += "- $($name): $($score)% success rate`n"
    }
    return $context
}

function Get-AIRepairIntelligence {
    if (-not (Test-Path $global:LearningDBPath)) { return "Historical Repair Intelligence:`n- No data available`n" }
    $db = Get-Content $global:LearningDBPath | ConvertFrom-Json
    if ($null -eq $db -or $null -eq $db.RepairPatterns) { return "Historical Repair Intelligence:`n- No data available`n" }
    
    $context = "Historical Repair Intelligence:`n"
    if ($db.RepairPatterns -and @($db.RepairPatterns).Count -gt 0) {
        foreach ($pattern in @($db.RepairPatterns)) {
            $err = $pattern.ErrorType
            $sol = $pattern.SuccessfulStrategy
            $context += "- When encountering '$err', a successful strategy was: '$sol'`n"
        }
    } else {
        $context += "- No historical repair data available yet.`n"
    }
    return $context
}

function Record-AIRepairPattern {
    param([string]$ErrorLog, [string]$RepairApplied)
    if (-not (Test-Path $global:LearningDBPath)) { return }
    $db = Get-Content $global:LearningDBPath | ConvertFrom-Json
    if ($null -eq $db) { $db = New-Object PSObject -Property @{ RepairPatterns = @() } }
    if ($null -eq $db.RepairPatterns) {
        $db | Add-Member -MemberType NoteProperty -Name "RepairPatterns" -Value @()
    }
    
    $shortError = $ErrorLog -replace "`n", " "
    $shortError = if ($shortError.Length -gt 100) { $shortError.Substring(0, 100) } else { $shortError }
    $shortRepair = $RepairApplied -replace "`n", " "
    $shortRepair = if ($shortRepair.Length -gt 100) { $shortRepair.Substring(0, 100) } else { $shortRepair }
    
    $pattern = New-Object PSObject -Property @{ ErrorType = $shortError; SuccessfulStrategy = $shortRepair }
    $db.RepairPatterns += $pattern
    
    $arr = @($db.RepairPatterns)
    if ($arr.Count -gt 10) { $db.RepairPatterns = $arr[-10..-1] }
    $db | ConvertTo-Json -Depth 5 | Set-Content $global:LearningDBPath
}

function Initialize-ProjectMemory {
    param([string]$ProjectPath)
    $memoryDirs = @(
        "architecture-history", "dependency-patterns", "repair-history", 
        "runtime-metrics", "successful-patterns", "failed-patterns", 
        "optimization-history", "prompt-history", "validation-history", "session-context"
    )
    foreach ($dir in $memoryDirs) {
        $fullPath = Join-Path $ProjectPath "ai-memory\$dir"
        if (-not (Test-Path $fullPath)) {
            New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
        }
    }
    
    $projectMeta = @{
        InitializedAt = (Get-Date).ToString("o")
        RepairCount = 0
        ValidationPasses = 0
        ValidationFailures = 0
    }
    $projectMeta | ConvertTo-Json | Set-Content (Join-Path $ProjectPath "ai-memory\project_metrics.json")
}

function Update-AIProjectMetrics {
    param([string]$ProjectPath, [string]$MetricType, [string]$Value)
    $metricsPath = Join-Path $ProjectPath "ai-memory\project_metrics.json"
    if (Test-Path $metricsPath) {
        $meta = Get-Content $metricsPath | ConvertFrom-Json
        if ($null -eq $meta) { return }
        if ($MetricType -eq "Repair") { $meta.RepairCount += 1 }
        elseif ($MetricType -eq "ValidationPass") { $meta.ValidationPasses += 1 }
        elseif ($MetricType -eq "ValidationFail") { $meta.ValidationFailures += 1 }
        $meta | ConvertTo-Json | Set-Content $metricsPath
    }
}

function Record-GlobalProjectOutcome {
    param([string]$FrameworkDetected, [bool]$IsSuccess, [int]$RepairsNeeded)
    if (-not (Test-Path $global:LearningDBPath)) { return }
    $db = Get-Content $global:LearningDBPath | ConvertFrom-Json
    if ($null -eq $db) { return }
    
    if ($null -ne $db.GlobalMetrics) {
        $db.GlobalMetrics.TotalProjects += 1
        if ($IsSuccess) { $db.GlobalMetrics.TotalSuccess += 1 }
        else { $db.GlobalMetrics.TotalFailures += 1 }
    }
    
    if ($null -ne $db.RepairStrategies) {
        $db.RepairStrategies.TotalRepairs += $RepairsNeeded
        if ($IsSuccess -and $RepairsNeeded -gt 0) { $db.RepairStrategies.Successes += 1 }
    }
    
    if ($FrameworkDetected -and $null -ne $db.FrameworkScores) {
        if ($null -eq $db.FrameworkScores.$FrameworkDetected) {
            $db.FrameworkScores | Add-Member -MemberType NoteProperty -Name $FrameworkDetected -Value (New-Object PSObject -Property @{ Successes = 0; Failures = 0; Score = 50 })
        }
        if ($IsSuccess) {
            $db.FrameworkScores.$FrameworkDetected.Successes += 1
        } else {
            $db.FrameworkScores.$FrameworkDetected.Failures += 1
        }
        
        $s = $db.FrameworkScores.$FrameworkDetected.Successes
        $f = $db.FrameworkScores.$FrameworkDetected.Failures
        $total = $s + $f
        if ($total -gt 0) {
            $db.FrameworkScores.$FrameworkDetected.Score = [math]::Round(($s / $total) * 100)
        }
    }
    
    $db | ConvertTo-Json -Depth 5 | Set-Content $global:LearningDBPath
}
