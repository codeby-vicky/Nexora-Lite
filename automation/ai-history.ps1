param()

$global:HistoryDBPath = "D:\AI\claude-local\memory\history_db.json"

if (-not (Test-Path $global:HistoryDBPath)) {
    $initialDB = @{
        Projects = @()
        Conversations = @()
    }
    $initialDB | ConvertTo-Json -Depth 5 | Set-Content $global:HistoryDBPath
}

function Record-ProjectHistory {
    param([string]$ProjectName, [string]$ProjectPath, [string]$Stack, [string]$LastActivity)
    if (-not (Test-Path $global:HistoryDBPath)) {
        $initialDB = @{ Projects = @(); Conversations = @() }
        $initialDB | ConvertTo-Json -Depth 5 | Set-Content $global:HistoryDBPath
    }
    
    $db = Get-Content $global:HistoryDBPath | ConvertFrom-Json
    if ($null -eq $db) {
        $db = New-Object PSObject -Property @{ Projects = @(); Conversations = @() }
    }
    if ($null -eq $db.Projects) {
        $db | Add-Member -MemberType NoteProperty -Name "Projects" -Value @()
    }
    
    $existing = $null
    foreach ($p in $db.Projects) {
        if ($p.ProjectName -eq $ProjectName) { $existing = $p; break }
    }
    
    if ($existing) {
        $existing.LastOpened = (Get-Date).ToString("o")
        $existing.LastActivity = $LastActivity
    } else {
        $newProj = New-Object PSObject -Property @{
            ProjectName = $ProjectName
            ProjectPath = $ProjectPath
            Stack = $Stack
            LastOpened = (Get-Date).ToString("o")
            LastActivity = $LastActivity
        }
        $db.Projects += $newProj
    }
    
    $db | ConvertTo-Json -Depth 5 | Set-Content $global:HistoryDBPath
}

function Get-ProjectHistory {
    if (-not (Test-Path $global:HistoryDBPath)) { return @() }
    $db = Get-Content $global:HistoryDBPath | ConvertFrom-Json
    if ($null -eq $db -or $null -eq $db.Projects) { return @() }
    return $db.Projects
}

function Record-Conversation {
    param([string]$ProjectName, [string]$Prompt, [string]$Response)
    if (-not (Test-Path $global:HistoryDBPath)) {
        $initialDB = @{ Projects = @(); Conversations = @() }
        $initialDB | ConvertTo-Json -Depth 5 | Set-Content $global:HistoryDBPath
    }
    
    $db = Get-Content $global:HistoryDBPath | ConvertFrom-Json
    if ($null -eq $db) {
        $db = New-Object PSObject -Property @{ Projects = @(); Conversations = @() }
    }
    if ($null -eq $db.Conversations) {
        $db | Add-Member -MemberType NoteProperty -Name "Conversations" -Value @()
    }
    
    $shortPrompt = $Prompt -replace "`n", " "
    $shortPrompt = if ($shortPrompt.Length -gt 200) { $shortPrompt.Substring(0, 200) } else { $shortPrompt }
    
    $newConv = New-Object PSObject -Property @{
        Timestamp = (Get-Date).ToString("o")
        ProjectName = $ProjectName
        Prompt = $shortPrompt
        ResponseSnippet = ($Response -replace "`n", " ").Substring(0, [math]::Min($Response.Length, 100))
    }
    
    $db.Conversations += $newConv
    $db | ConvertTo-Json -Depth 5 | Set-Content $global:HistoryDBPath
}

function Search-EngineeringMemory {
    param([string]$Query)
    if (-not (Test-Path $global:HistoryDBPath)) { return @() }
    $db = Get-Content $global:HistoryDBPath | ConvertFrom-Json
    if ($null -eq $db -or $null -eq $db.Conversations) { return @() }
    
    $results = @()
    foreach ($c in $db.Conversations) {
        if ($c.Prompt -match $Query -or $c.ResponseSnippet -match $Query) {
            $results += $c
        }
    }
    return $results
}
