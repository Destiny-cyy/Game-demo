param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectRoot,

    [Parameter(Mandatory = $true)]
    [string]$ComponentName,

    [string]$RootType = 'PanelContainer',
    [string]$BaseDir = 'scenes/ui/components',
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$scenePath = Join-Path $BaseDir ($ComponentName + '.tscn')
$scriptPath = Join-Path $BaseDir ($ComponentName + '.gd')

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
$sceneFull = Join-Path $projectRootFull $scenePath
$scriptFull = Join-Path $projectRootFull $scriptPath
Assert-UnderProjectRoot $projectRootFull $sceneFull 'Component scene path'
Assert-UnderProjectRoot $projectRootFull $scriptFull 'Component script path'

if (((Test-Path $sceneFull) -or (Test-Path $scriptFull)) -and (-not $Force)) {
    throw "Component already exists: $ComponentName. Re-run with -Force to overwrite."
}

$scriptDirOut = Split-Path -Parent $scriptFull
if (-not (Test-Path $scriptDirOut)) { New-Item -ItemType Directory -Path $scriptDirOut -Force | Out-Null }

$className = $ComponentName
$gd = @"
class_name $className
extends $RootType

## $className - UI component
## Fill in setup, binding and styling logic here.

func _ready() -> void:
	pass
"@
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($scriptFull, ($gd.TrimStart() -replace "`r`n", "`n"), $utf8NoBom)

& (Join-Path $scriptDir 'new-godot-control-scene.ps1') `
    -ProjectRoot $ProjectRoot `
    -ScenePath $scenePath `
    -RootName $ComponentName `
    -RootType $RootType `
    -ScriptPath $scriptPath `
    -Force:$Force

Write-Output "Component template created: $sceneFull + $scriptFull"
