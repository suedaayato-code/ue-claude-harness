# Project rule checks for an Unreal Engine project (no build, no editor; takes a few seconds).
# Turns rules written in CLAUDE.md into commands that pass or fail.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\Checks\check_rules.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File Tools\Checks\check_rules.ps1 -ProjectRoot D:\MyGame -Config D:\MyGame\Tools\Checks\check_rules.config.psd1
#
# Output: one "CHECK <name> PASS|FAIL|SKIP ..." line per check, then "CHECKS RESULT PASS|FAIL".
# Exit code: number of failed checks (0 = all passed).
#
# Configure it in one of two ways:
#   1. Edit the $Settings block below, or
#   2. Put a check_rules.config.psd1 next to this script (or pass -Config). Keys in that file
#      override the defaults below. See check_rules.config.example.psd1.
# A check whose setting is empty is reported as SKIP, so you can turn checks on one by one.
#
# ASCII only on purpose: Windows PowerShell 5.1 reads BOM-less files as ANSI.

param(
    [string]$ProjectRoot = '',
    [string]$Config = ''
)

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Settings (paths are relative to the project root)
# ---------------------------------------------------------------------------
$Settings = @{
    # 1. json: every *.json file in these folders must parse.
    JsonDirs          = @('Content\Data')

    # 2. assetrefs: every "/Game/..." path written in those JSON files must exist
    #    as a .uasset or .umap under this folder.
    ContentDir        = 'Content'

    # 3. builders: generated assets are only made by scripts, so those scripts must still exist.
    BuilderDir        = 'Tools\AssetPipeline'
    BuilderScripts    = @()          # e.g. @('01_build_level.py', '02_import_props.py')

    # 4. notices: every top-level folder under ArtDir must be credited in NoticesFile.
    #    NoticesMap: folder name -> text that must appear in NoticesFile.
    #    NoticesSkip: folders that are your own work and need no credit.
    NoticesFile       = 'THIRD_PARTY_NOTICES.md'
    ArtDir            = 'Content\Art'
    NoticesMap        = @{}          # e.g. @{ 'KenneyProps' = 'Kenney' }
    NoticesSkip       = @('Materials')

    # 5. forbidden: names that must never appear in tracked file paths or in your code and data
    #    (for example, names from a kit whose license you cannot ship). Regex, case-sensitive.
    ForbiddenPattern  = ''           # e.g. 'SomeKitName|SKP_[A-Z]'
    ForbiddenDirs     = @('Source', 'Content\Data', 'Tools')
    ForbiddenExts     = @('*.h', '*.cpp', '*.cs', '*.json', '*.py', '*.ini')
}

# ---------------------------------------------------------------------------

if ($ProjectRoot -eq '') { $ProjectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$Root = (Resolve-Path $ProjectRoot).Path
if ($Config -eq '') {
    $default = Join-Path $PSScriptRoot 'check_rules.config.psd1'
    if (Test-Path $default) { $Config = $default }
}
if ($Config -ne '') {
    $overrides = Import-PowerShellDataFile -Path $Config
    foreach ($k in $overrides.Keys) {
        if (-not $Settings.ContainsKey($k)) { throw "Unknown setting '$k' in $Config" }
        $Settings[$k] = $overrides[$k]
    }
}
Set-Location $Root
$failed = 0

function Report($name, $problems) {
    $problems = @($problems)
    if ($problems.Count -eq 0) {
        Write-Output "CHECK $name PASS"
    } else {
        $script:failed++
        Write-Output "CHECK $name FAIL ($($problems.Count))"
        $problems | Select-Object -First 20 | ForEach-Object { Write-Output "  $_" }
    }
}
function Skip($name, $why) { Write-Output "CHECK $name SKIP ($why)" }

# 1. json + 2. assetrefs
$jsonFiles = @()
foreach ($d in @($Settings.JsonDirs)) {
    if ($d -and (Test-Path $d)) { $jsonFiles += Get-ChildItem $d -Filter *.json -File }
}
if ($jsonFiles.Count -eq 0) {
    Skip 'json' 'no JsonDirs with .json files'
    Skip 'assetrefs' 'no JsonDirs with .json files'
} else {
    $bad = @()
    foreach ($f in $jsonFiles) {
        try { [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8) | ConvertFrom-Json | Out-Null }
        catch { $bad += "$($f.FullName.Substring($Root.Length + 1)): $($_.Exception.Message.Split([Environment]::NewLine)[0])" }
    }
    Report "json($($jsonFiles.Count))" $bad

    $missing = @()
    $refs = @($jsonFiles | Select-String -Pattern '"(/Game/[^"]+)"' -AllMatches |
        ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    foreach ($r in $refs) {
        $pkg = ($r -split '\.')[0] -replace '^/Game/', ''
        $base = Join-Path $Settings.ContentDir ($pkg -replace '/', '\')
        if (-not ((Test-Path "$base.uasset") -or (Test-Path "$base.umap"))) { $missing += $r }
    }
    Report "assetrefs($($refs.Count))" $missing
}

# 3. builders
if (@($Settings.BuilderScripts).Count -eq 0) {
    Skip 'builders' 'BuilderScripts is empty'
} else {
    $gone = @($Settings.BuilderScripts | Where-Object { -not (Test-Path (Join-Path $Settings.BuilderDir $_)) } |
        ForEach-Object { "$($Settings.BuilderDir)\$_ is missing" })
    Report "builders($(@($Settings.BuilderScripts).Count))" $gone
}

# 4. notices
if ($Settings.NoticesMap.Count -eq 0) {
    Skip 'notices' 'NoticesMap is empty'
} elseif (-not (Test-Path $Settings.ArtDir)) {
    Skip 'notices' "no $($Settings.ArtDir) folder"
} elseif (-not (Test-Path $Settings.NoticesFile)) {
    Report 'notices' @("$($Settings.NoticesFile) is missing")
} else {
    $notices = Get-Content $Settings.NoticesFile -Raw -Encoding UTF8
    $map = $Settings.NoticesMap
    $unlisted = @()
    foreach ($d in Get-ChildItem $Settings.ArtDir -Directory) {
        if (@($Settings.NoticesSkip) -contains $d.Name) { continue }
        if (-not $map.ContainsKey($d.Name)) {
            $unlisted += "$($Settings.ArtDir)\$($d.Name): new folder, credit it in $($Settings.NoticesFile) and add it to NoticesMap"
            continue
        }
        if ($notices -notmatch [regex]::Escape($map[$d.Name])) {
            $unlisted += "$($Settings.ArtDir)\$($d.Name): '$($map[$d.Name])' not in $($Settings.NoticesFile)"
        }
    }
    Report 'notices' $unlisted
}

# 5. forbidden
if ($Settings.ForbiddenPattern -eq '') {
    Skip 'forbidden' 'ForbiddenPattern is empty'
} else {
    $hits = @()
    # Windows PowerShell 5.1 turns git's stderr into an error, so relax the preference for this probe.
    $inGit = $false
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $ErrorActionPreference = 'Continue'
        $inGit = ((git rev-parse --is-inside-work-tree 2>$null) -eq 'true')
        $ErrorActionPreference = 'Stop'
    }
    if ($inGit) {
        $hits += git ls-files | Select-String -Pattern $Settings.ForbiddenPattern -CaseSensitive | ForEach-Object { "path: $_" }
    }
    $dirs = @($Settings.ForbiddenDirs | Where-Object { Test-Path $_ })
    if ($dirs.Count -gt 0) {
        $hits += Get-ChildItem $dirs -Recurse -File -Include $Settings.ForbiddenExts |
            Select-String -Pattern $Settings.ForbiddenPattern -CaseSensitive |
            ForEach-Object { "$($_.Path.Substring($Root.Length + 1)):$($_.LineNumber): $($_.Line.Trim())" }
    }
    Report 'forbidden' $hits
}

# Add your own checks here. Keep each one fast (seconds), print "CHECK <name> PASS|FAIL",
# and list the exact file and line to fix under a FAIL.

if ($failed -eq 0) { Write-Output 'CHECKS RESULT PASS' } else { Write-Output "CHECKS RESULT FAIL ($failed)" }
exit $failed
