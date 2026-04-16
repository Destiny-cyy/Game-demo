param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectRoot,

    [Parameter(Mandatory = $true)]
    [string[]]$ScenePaths,

    [Parameter(Mandatory = $true)]
    [string]$ThemePath,

    [switch]$Backup
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$themeScript = Join-Path $scriptDir 'set-godot-scene-theme.ps1'

foreach ($scenePath in $ScenePaths) {
    & $themeScript `
        -ProjectRoot $ProjectRoot `
        -ScenePath $scenePath `
        -ThemePath $ThemePath `
        -Backup:$Backup
}
