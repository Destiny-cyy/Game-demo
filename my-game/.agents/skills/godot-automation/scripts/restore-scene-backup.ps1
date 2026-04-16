param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectRoot,

    [Parameter(Mandatory = $true)]
    [string]$ScenePath,

    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Resolve-FullPath([string]$ProjectRootPath, [string]$PathValue) {
    if ([System.IO.Path]::IsPathRooted($PathValue)) {
        return [System.IO.Path]::GetFullPath($PathValue)
    }
    return [System.IO.Path]::GetFullPath((Join-Path $ProjectRootPath $PathValue))
}

function Assert-UnderProjectRoot([string]$ProjectRootPath, [string]$FullPath, [string]$Label) {
    $projectRootFull = [System.IO.Path]::GetFullPath($ProjectRootPath)
    if (-not $projectRootFull.EndsWith([System.IO.Path]::DirectorySeparatorChar)) {
        $projectRootFull += [System.IO.Path]::DirectorySeparatorChar
    }
    $targetFull = [System.IO.Path]::GetFullPath($FullPath)
    if (-not $targetFull.StartsWith($projectRootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "$Label must stay under project root: $targetFull"
    }
}

$projectRootFull = [System.IO.Path]::GetFullPath($ProjectRoot)
$sceneFull = Resolve-FullPath $projectRootFull $ScenePath
Assert-UnderProjectRoot $projectRootFull $sceneFull 'Scene path'
if (-not [System.IO.Path]::GetExtension($sceneFull).Equals('.tscn', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Only .tscn scene files can be restored: $sceneFull"
}
$backupFull = "$sceneFull.bak"

if (-not (Test-Path $sceneFull)) {
    throw "Scene not found: $sceneFull"
}
if (-not (Test-Path $backupFull)) {
    throw "Backup not found: $backupFull"
}
if (-not $Force) {
    throw "This will overwrite the current scene. Re-run with -Force: $sceneFull"
}

Copy-Item -LiteralPath $backupFull -Destination $sceneFull -Force
Write-Output "Scene restored from backup: $sceneFull"
