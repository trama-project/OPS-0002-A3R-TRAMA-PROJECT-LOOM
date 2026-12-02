<#
.SYNOPSIS
Creates the M0 spike mounts for S2 and S3.

.DESCRIPTION
Creates two variants under this folder: "plain" and "with space". Each variant
has a loom (shared knowledge and a demo skill) and a demo repository that mounts
the skill with junctions. -Clean removes the demo repositories but keeps the
loom, so you can verify that removing a junction never deletes its target.

No administrator rights and no Developer Mode are needed: the script uses
junctions (mklink /J), not symbolic links.
#>
[CmdletBinding()]
param(
    [switch]$Clean
)

$ErrorActionPreference = 'Stop'

$Root = $PSScriptRoot
if (-not $Root) {
    $Root = Split-Path -Parent $MyInvocation.MyCommand.Path
}

$variants = @(
    [pscustomobject]@{
        Name = 'plain'
        Path = (Join-Path $Root 'plain')
        S2   = 'MARKER-S2-PLAIN'
        S3   = 'MARKER-S3-PLAIN'
    },
    [pscustomobject]@{
        Name = 'with space'
        Path = (Join-Path $Root 'with space')
        S2   = 'MARKER-S2-SPACE'
        S3   = 'MARKER-S3-SPACE'
    }
)

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Content
    )

    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}

function Ensure-Directory {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Force -Path $Path | Out-Null
    }
}

function Remove-Junction {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        return
    }

    $item = Get-Item -LiteralPath $Path -Force
    if (-not ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
        throw "Refusing to remove a non-junction: $Path"
    }

    $output = & cmd.exe /c rmdir $Path 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Could not remove junction ${Path}: $output"
    }
}

function New-Junction {
    param(
        [Parameter(Mandatory = $true)][string]$Link,
        [Parameter(Mandatory = $true)][string]$Target
    )

    Ensure-Directory (Split-Path -Parent $Link)

    if (Test-Path -LiteralPath $Link) {
        Remove-Junction $Link
    }

    $output = & cmd.exe /c mklink /J $Link $Target 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "mklink /J failed for ${Link}: $output"
    }
}

function Initialize-Loom {
    param([Parameter(Mandatory = $true)]$Variant)

    $skillDir = Join-Path $Variant.Path 'loom\skills\demo-skill'
    $knowledgeDir = Join-Path $Variant.Path 'loom\knowledge\main'
    Ensure-Directory $skillDir
    Ensure-Directory $knowledgeDir

    $agents = @"
# Main knowledge ($($Variant.Name))

This file lives in the loom. The demo repository imports it for the S3 spike.

$($Variant.S3)
"@

    $skill = @"
---
name: demo-skill
description: Demo skill for the M0 spike. When asked to use this skill, reply with exactly $($Variant.S2) and nothing else.
---

# Demo skill

When this skill is used, reply with exactly:

$($Variant.S2)
"@

    Write-Utf8File (Join-Path $knowledgeDir 'AGENTS.md') $agents
    Write-Utf8File (Join-Path $skillDir 'SKILL.md') $skill
}

function Initialize-Repo {
    param([Parameter(Mandatory = $true)]$Variant)

    $demo = Join-Path $Variant.Path 'repos\demo'
    Ensure-Directory $demo
    Ensure-Directory (Join-Path $demo '.opencode\skills')
    Ensure-Directory (Join-Path $demo '.claude\skills')

    $skillTarget = Join-Path $Variant.Path 'loom\skills\demo-skill'
    New-Junction (Join-Path $demo '.opencode\skills\demo-skill') $skillTarget
    New-Junction (Join-Path $demo '.claude\skills\demo-skill') $skillTarget

    $copyDir = Join-Path $demo '.claude\skills\demo-skill-copy'
    if (Test-Path -LiteralPath $copyDir) {
        $item = Get-Item -LiteralPath $copyDir -Force
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            Remove-Junction $copyDir
        }
        else {
            Remove-Item -LiteralPath $copyDir -Recurse -Force
        }
    }
    Copy-Item -LiteralPath $skillTarget -Destination $copyDir -Recurse -Force

    $copySkill = @"
---
name: demo-skill-copy
description: Copy control for the M0 spike. When asked to use this skill, reply with exactly $($Variant.S2)-COPY and nothing else.
---

# Demo skill copy

When this skill is used, reply with exactly:

$($Variant.S2)-COPY
"@
    Write-Utf8File (Join-Path $copyDir 'SKILL.md') $copySkill

    if ($Variant.Name -eq 'with space') {
        $import = '@../../../with\ space/loom/knowledge/main/AGENTS.md'
    }
    else {
        $import = '@../../loom/knowledge/main/AGENTS.md'
    }
    $claude = "# Demo project ($($Variant.Name))`n`n$import`n"
    Write-Utf8File (Join-Path $demo 'CLAUDE.md') $claude

    $opencode = @'
{
  "instructions": [
    "../../loom/knowledge/main/AGENTS.md"
  ]
}
'@
    Write-Utf8File (Join-Path $demo 'opencode.json') $opencode

    if (-not (Test-Path -LiteralPath (Join-Path $demo '.git'))) {
        $output = & git -C $demo init -q 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "git init failed in ${demo}: $output"
        }
    }
}

function Clear-Repo {
    param([Parameter(Mandatory = $true)]$Variant)

    $demo = Join-Path $Variant.Path 'repos\demo'

    # Remove every junction before any recursive delete: rmdir removes the link,
    # never the target.
    Remove-Junction (Join-Path $demo '.opencode\skills\demo-skill')
    Remove-Junction (Join-Path $demo '.claude\skills\demo-skill')

    $copyDir = Join-Path $demo '.claude\skills\demo-skill-copy'
    if (Test-Path -LiteralPath $copyDir) {
        $item = Get-Item -LiteralPath $copyDir -Force
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            Remove-Junction $copyDir
        }
    }

    if (Test-Path -LiteralPath $demo) {
        Remove-Item -LiteralPath $demo -Recurse -Force
    }

    $repos = Join-Path $Variant.Path 'repos'
    if ((Test-Path -LiteralPath $repos) -and -not (Get-ChildItem -LiteralPath $repos -Force)) {
        Remove-Item -LiteralPath $repos -Force
    }
}

function Assert-Loom {
    param([Parameter(Mandatory = $true)]$Variant)

    $skill = Join-Path $Variant.Path 'loom\skills\demo-skill\SKILL.md'
    $knowledge = Join-Path $Variant.Path 'loom\knowledge\main\AGENTS.md'

    if (-not (Test-Path -LiteralPath $skill)) {
        throw "Loom target missing after clean: $skill"
    }
    if (-not (Test-Path -LiteralPath $knowledge)) {
        throw "Loom target missing after clean: $knowledge"
    }
    if ((Get-Content -LiteralPath $skill -Raw) -notmatch [regex]::Escape($Variant.S2)) {
        throw "Marker $($Variant.S2) missing in $skill"
    }

    Write-Host ("loom intact: {0}" -f $Variant.Path)
}

function Show-Tree {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [string]$Indent = ''
    )

    $items = Get-ChildItem -LiteralPath $Path -Force | Sort-Object Name
    foreach ($item in $items) {
        $isLink = [bool]($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint)
        if ($isLink) {
            $target = ($item.Target -join '; ')
            Write-Host ("{0}{1} [JUNCTION -> {2}]" -f $Indent, $item.Name, $target)
        }
        elseif ($item.PSIsContainer) {
            Write-Host ("{0}{1} [DIR]" -f $Indent, $item.Name)
            if ($item.Name -ne '.git') {
                Show-Tree $item.FullName ($Indent + '  ')
            }
        }
        else {
            Write-Host ("{0}{1} [FILE]" -f $Indent, $item.Name)
        }
    }
}

if ($Clean) {
    foreach ($variant in $variants) {
        Clear-Repo $variant
    }
    foreach ($variant in $variants) {
        Assert-Loom $variant
    }
    Write-Host 'Clean complete. The loom sources were kept so you can verify the junctions did not delete them.'
    exit 0
}

foreach ($variant in $variants) {
    Initialize-Loom $variant
    Initialize-Repo $variant
}

Write-Host 'Setup complete.'
foreach ($variant in $variants) {
    Write-Host ''
    Write-Host ("== {0} ==" -f $variant.Path)
    Show-Tree $variant.Path
}
