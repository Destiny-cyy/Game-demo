param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectRoot,

    [Parameter(Mandatory = $true)]
    [string]$ScenePath,

    [Parameter(Mandatory = $true)]
    [string]$ThemePath,

    [string]$RootNodeName,
    [switch]$Backup
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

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

function To-ResPath([string]$ProjectRootPath, [string]$FullPath) {
    Assert-UnderProjectRoot $ProjectRootPath $FullPath 'Resource path'
    $relative = Get-RelativePathCompat $ProjectRootPath $FullPath
    $relative = $relative.Replace('\\', '/')
    return "res://$relative"
}

function Update-SceneLoadSteps([string]$SceneText) {
    $extCount = [regex]::Matches($SceneText, '(?m)^\[ext_resource .*\]$').Count
    $subCount = [regex]::Matches($SceneText, '(?m)^\[sub_resource .*\]$').Count
    $loadSteps = $extCount + $subCount + 1
    $headerPattern = '^\[gd_scene\b([^\]]*)\]'
    $headerMatch = [regex]::Match($SceneText, $headerPattern, [System.Text.RegularExpressions.RegexOptions]::Multiline)
    if (-not $headerMatch.Success) {
        throw "Invalid scene header: missing [gd_scene]"
    }
    if ($headerMatch.Groups[1].Value -match '\bload_steps=\d+\b') {
        return [regex]::Replace(
            $SceneText,
            '(^\[gd_scene\b[^\]]*?\bload_steps=)(\d+)',
            { param($match) $match.Groups[1].Value + $loadSteps },
            [System.Text.RegularExpressions.RegexOptions]::Multiline
        )
    }
    $newHeader = "[gd_scene load_steps=$loadSteps$($headerMatch.Groups[1].Value)]"
    return $SceneText.Substring(0, $headerMatch.Index) + $newHeader + $SceneText.Substring($headerMatch.Index + $headerMatch.Length)
}

function Get-NextExtResourceId([string]$SceneText, [string]$Suffix) {
    $maxIndex = 0
    foreach ($match in [regex]::Matches($SceneText, '(?m)^\[ext_resource [^\]]* id="([^"]+)"\]$')) {
        $idValue = $match.Groups[1].Value
        $numericMatch = [regex]::Match($idValue, '^(?<n>\d+)')
        if ($numericMatch.Success) {
            $index = [int]$numericMatch.Groups['n'].Value
            if ($index -gt $maxIndex) {
                $maxIndex = $index
            }
        }
    }
    return ('{0}_{1}' -f ($maxIndex + 1), $Suffix)
}

# --- Main ---

$projectRootFull = [System.IO.Path]::GetFullPath($ProjectRoot)
$sceneFull = Resolve-FullPath $projectRootFull $ScenePath
$themeFull = Resolve-FullPath $projectRootFull $ThemePath
Assert-UnderProjectRoot $projectRootFull $sceneFull 'Scene path'
Assert-UnderProjectRoot $projectRootFull $themeFull 'Theme path'
$themeRes = To-ResPath $projectRootFull $themeFull

if (-not [System.IO.File]::Exists($sceneFull)) {
    throw "Scene does not exist: $sceneFull"
}
if (-not [System.IO.File]::Exists($themeFull)) {
    throw "Theme does not exist: $themeFull"
}

$utf8 = New-Object System.Text.UTF8Encoding($false)
$text = [System.IO.File]::ReadAllText($sceneFull, $utf8)

if ($Backup) {
    [System.IO.File]::Copy($sceneFull, "$sceneFull.bak", $true)
}

if (-not $RootNodeName) {
    $rootMatch = [regex]::Match($text, '(?m)^\[node name="([^"]+)"')
    if (-not $rootMatch.Success) {
        throw "Cannot auto-detect root node: $sceneFull"
    }
    $RootNodeName = $rootMatch.Groups[1].Value
}

$themeLinePattern = '(?m)^\[ext_resource type="Theme"(?: [^\]]*)? path="' + [regex]::Escape($themeRes) + '" id="([^"]+)"\]$'
$themeLineMatch = [regex]::Match($text, $themeLinePattern)
if ($themeLineMatch.Success) {
    $themeId = $themeLineMatch.Groups[1].Value
}
else {
    $extMatches = [regex]::Matches($text, '(?m)^\[ext_resource .*\]$')
    $themeId = Get-NextExtResourceId $text 'theme'
    $newThemeLine = "[ext_resource type=`"Theme`" path=`"$themeRes`" id=`"$themeId`"]"

    if ($extMatches.Count -gt 0) {
        $last = $extMatches[$extMatches.Count - 1]
        $insertAt = $last.Index + $last.Length
        $text = $text.Insert($insertAt, "`n$newThemeLine")
    }
    else {
        $sceneHeaderMatch = [regex]::Match($text, '^\[gd_scene[^\]]*\]')
        if (-not $sceneHeaderMatch.Success) {
            throw "Invalid scene header: $sceneFull"
        }
        $insertAt = $sceneHeaderMatch.Index + $sceneHeaderMatch.Length
        $text = $text.Insert($insertAt, "`n`n$newThemeLine")
    }
}

$rootPattern = '(?ms)(^\[node name="' + [regex]::Escape($RootNodeName) + '"[^\r\n]*\]\r?\n)(.*?)(?=^\[|\Z)'
$rootMatch2 = [regex]::Match($text, $rootPattern)
if (-not $rootMatch2.Success) {
    throw "Root node block not found: $RootNodeName"
}

$header = $rootMatch2.Groups[1].Value
$body = $rootMatch2.Groups[2].Value
$body = [regex]::Replace($body, '(?m)^theme = ExtResource\("[^"]+"\)\r?\n?', '')
if ($body.Length -gt 0 -and -not $body.EndsWith("`n")) {
    $body += "`n"
}
$body += 'theme = ExtResource("' + $themeId + '")' + "`n"

$newBlock = $header + $body
$text = $text.Substring(0, $rootMatch2.Index) + $newBlock + $text.Substring($rootMatch2.Index + $rootMatch2.Length)
$text = Update-SceneLoadSteps $text
[System.IO.File]::WriteAllText($sceneFull, $text, $utf8)

Write-Output "Theme mounted on root node '$RootNodeName': $sceneFull"
