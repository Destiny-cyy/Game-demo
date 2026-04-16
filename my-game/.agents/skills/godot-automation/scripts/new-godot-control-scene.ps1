param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectRoot,

    [Parameter(Mandatory = $true)]
    [string]$ScenePath,

    [Parameter(Mandatory = $true)]
    [string]$RootName,

    [string]$RootType = 'Control',
    [string]$ScriptPath,
    [string]$ThemePath,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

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

function Resolve-FullPath([string]$ProjectRootPath, [string]$PathValue) {
    if ([System.IO.Path]::IsPathRooted($PathValue)) {
        return [System.IO.Path]::GetFullPath($PathValue)
    }
    return [System.IO.Path]::GetFullPath((Join-Path $ProjectRootPath $PathValue))
}

function Get-RelativePathCompat([string]$BasePath, [string]$TargetPath) {
    $baseFull = [System.IO.Path]::GetFullPath($BasePath)
    if (-not $baseFull.EndsWith([System.IO.Path]::DirectorySeparatorChar)) {
        $baseFull += [System.IO.Path]::DirectorySeparatorChar
    }
    $baseUri = New-Object System.Uri($baseFull)
    $targetUri = New-Object System.Uri([System.IO.Path]::GetFullPath($TargetPath))
    return [System.Uri]::UnescapeDataString($baseUri.MakeRelativeUri($targetUri).ToString())
}

function To-ResPath([string]$ProjectRootPath, [string]$FullPath) {
    Assert-UnderProjectRoot $ProjectRootPath $FullPath 'Resource path'
    $relative = Get-RelativePathCompat $ProjectRootPath $FullPath
    $relative = $relative.Replace('\\', '/')
    return "res://$relative"
}

# --- Main ---

$projectRootFull = [System.IO.Path]::GetFullPath($ProjectRoot)
$sceneFull = Resolve-FullPath $projectRootFull $ScenePath
Assert-UnderProjectRoot $projectRootFull $sceneFull 'Scene path'
$sceneDir = [System.IO.Path]::GetDirectoryName($sceneFull)
if (-not [System.IO.Directory]::Exists($sceneDir)) {
    [System.IO.Directory]::CreateDirectory($sceneDir) | Out-Null
}

if ((-not $Force) -and [System.IO.File]::Exists($sceneFull)) {
    throw "Scene already exists: $sceneFull. Re-run with -Force to overwrite."
}

$extLines = New-Object System.Collections.Generic.List[string]
$properties = New-Object System.Collections.Generic.List[string]
$loadSteps = 1

if ($ScriptPath) {
    $scriptFull = Resolve-FullPath $projectRootFull $ScriptPath
    if (-not [System.IO.File]::Exists($scriptFull)) {
        throw "Script path does not exist: $scriptFull"
    }
    $scriptRes = To-ResPath $projectRootFull $scriptFull
    $extLines.Add("[ext_resource type=`"Script`" path=`"$scriptRes`" id=`"1_script`"]")
    $properties.Add('script = ExtResource("1_script")')
    $loadSteps += 1
}

if ($ThemePath) {
    $themeFull = Resolve-FullPath $projectRootFull $ThemePath
    if (-not [System.IO.File]::Exists($themeFull)) {
        throw "Theme path does not exist: $themeFull"
    }
    $themeRes = To-ResPath $projectRootFull $themeFull
    $extLines.Add("[ext_resource type=`"Theme`" path=`"$themeRes`" id=`"2_theme`"]")
    $properties.Add('theme = ExtResource("2_theme")')
    $loadSteps += 1
}

$properties.Add('layout_mode = 3')
$properties.Add('anchors_preset = 15')
$properties.Add('anchor_right = 1.0')
$properties.Add('anchor_bottom = 1.0')
$properties.Add('grow_horizontal = 2')
$properties.Add('grow_vertical = 2')

$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("[gd_scene load_steps=$loadSteps format=3]")
$lines.Add('')
foreach ($line in $extLines) { $lines.Add($line) }
if ($extLines.Count -gt 0) { $lines.Add('') }
$lines.Add("[node name=`"$RootName`" type=`"$RootType`"]")
foreach ($line in $properties) { $lines.Add($line) }
$lines.Add('')

$content = [string]::Join("`n", $lines)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($sceneFull, $content, $utf8NoBom)

Write-Output "Scene created: $sceneFull"
