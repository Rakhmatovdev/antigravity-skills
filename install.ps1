# Installs or updates the fullstack-engineering skills & global rule for
# Google Antigravity, OpenAI Codex CLI, and Claude Code.
# Works with `irm <url> | iex` or run locally from the repo folder.
#
# Optional environment variables:
#   AGY_SKILLS_REF     branch or tag to install (default: main)
#   AGY_SKILLS_TARGET  git checkout dir (default: ~/.gemini/config/plugins/fullstack-engineering)
#   AGY_SKILLS_AGENTS  comma-separated targets: all, antigravity, codex, claude (default: all)
#   AGY_SKILLS_COPY    set to 1 to copy skill folders instead of creating NTFS junctions
$ErrorActionPreference = 'Stop'

$repo = 'https://github.com/Rakhmatovdev/antigravity-skills.git'
$ref = if ($env:AGY_SKILLS_REF) { $env:AGY_SKILLS_REF } else { 'main' }
$target = if ($env:AGY_SKILLS_TARGET) { $env:AGY_SKILLS_TARGET } else { Join-Path $HOME '.gemini\config\plugins\fullstack-engineering' }
$agentsRaw = if ($env:AGY_SKILLS_AGENTS) { $env:AGY_SKILLS_AGENTS } else { 'all' }
$useCopy = ($env:AGY_SKILLS_COPY -eq '1')
$agents = @($agentsRaw.ToLowerInvariant().Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$enableAll = $agents -contains 'all'
$enableCodex = $enableAll -or ($agents -contains 'codex')
$enableClaude = $enableAll -or ($agents -contains 'claude')

function Invoke-Git {
    git @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed with exit code $LASTEXITCODE" }
}

function Sync-SkillDir {
    param(
        [Parameter(Mandatory)][string]$SourceDir,
        [Parameter(Mandatory)][string]$DestSkillsRoot,
        [Parameter(Mandatory)][string]$BackupRoot,
        [Parameter(Mandatory)][bool]$CopyMode
    )
    New-Item -ItemType Directory -Force -Path $DestSkillsRoot | Out-Null
    $skillFolders = Get-ChildItem -LiteralPath $SourceDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }
    $count = 0

    foreach ($skill in $skillFolders) {
        $dest = Join-Path $DestSkillsRoot $skill.Name
        if (Test-Path -LiteralPath $dest) {
            $item = Get-Item -LiteralPath $dest -Force
            $isReparse = [bool]($item.Attributes -band [IO.FileAttributes]::ReparsePoint)
            if ($isReparse) {
                # Safe unlink: removes the junction/symlink itself without touching source files.
                [IO.Directory]::Delete($dest)
            } elseif ($CopyMode) {
                Remove-Item -LiteralPath $dest -Recurse -Force
            } else {
                New-Item -ItemType Directory -Force -Path $BackupRoot | Out-Null
                $backupPath = Join-Path $BackupRoot "$($skill.Name).bak-$(Get-Date -Format 'yyyyMMddHHmmss')"
                Move-Item -LiteralPath $dest -Destination $backupPath
                Write-Warning "Existing non-linked skill moved to $backupPath"
            }
        }

        if ($CopyMode) {
            Copy-Item -LiteralPath $skill.FullName -Destination $dest -Recurse -Force
        } else {
            New-Item -ItemType Junction -Path $dest -Target $skill.FullName | Out-Null
        }
        $count++
    }
    return $count
}

function Update-ManagedRuleFile {
    param(
        [Parameter(Mandatory)][string]$RuleSource,
        [Parameter(Mandatory)][string]$DestFile
    )
    $startMarker = '<!-- fullstack-engineering:start -->'
    $endMarker = '<!-- fullstack-engineering:end -->'
    $ruleBody = ([IO.File]::ReadAllText($RuleSource, [Text.Encoding]::UTF8)).Trim()
    $managedBlock = "$startMarker`n$ruleBody`n$endMarker"

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $DestFile) | Out-Null
    if (Test-Path -LiteralPath $DestFile) {
        $existing = [IO.File]::ReadAllText($DestFile, [Text.Encoding]::UTF8)
        $pattern = "(?s)$([regex]::Escape($startMarker)).*?$([regex]::Escape($endMarker))"
        if ($existing -match $pattern) {
            $updated = [regex]::Replace($existing, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $managedBlock })
        } elseif ([string]::IsNullOrWhiteSpace($existing)) {
            $updated = "$managedBlock`n"
        } else {
            $updated = "$($existing.TrimEnd())`n`n$managedBlock`n"
        }
    } else {
        $updated = "$managedBlock`n"
    }

    [IO.File]::WriteAllText($DestFile, $updated, (New-Object Text.UTF8Encoding($false)))
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git is required. Install it from https://git-scm.com/downloads and re-run.'
}

if (Test-Path (Join-Path $target '.git')) {
    Write-Host "Updating fullstack-engineering ($ref) in $target ..." -ForegroundColor Cyan
    Invoke-Git -C $target fetch --quiet origin $ref
    Invoke-Git -C $target checkout --quiet $ref
    Invoke-Git -C $target pull --ff-only --quiet origin $ref
} else {
    if (Test-Path -LiteralPath $target) {
        $backup = "$target.bak-$(Get-Date -Format 'yyyyMMddHHmmss')"
        Move-Item -LiteralPath $target -Destination $backup
        Write-Warning "Existing non-git folder moved to $backup"
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    Write-Host "Installing fullstack-engineering ($ref) into $target ..." -ForegroundColor Cyan
    Invoke-Git clone --quiet --branch $ref $repo $target
}

$skillsSource = Join-Path $target 'skills'
$ruleSource = Join-Path $target 'rules\AGENTS.md'
$modeLabel = if ($useCopy) { 'copied' } else { 'linked via junction' }

Write-Host "  [Antigravity] Active globally at: $target" -ForegroundColor Green

if ($enableCodex) {
    $codexSkillsRoot = Join-Path $HOME '.agents\skills'
    $codexBackupRoot = Join-Path $HOME '.agents\.skill-backups'
    $n = Sync-SkillDir -SourceDir $skillsSource -DestSkillsRoot $codexSkillsRoot -BackupRoot $codexBackupRoot -CopyMode $useCopy
    Write-Host "  [Codex / Open standard] $n skills $modeLabel -> $codexSkillsRoot" -ForegroundColor Green

    $codexDir = Join-Path $HOME '.codex'
    if ((Test-Path -LiteralPath $codexDir) -or ($agents -contains 'codex')) {
        $codexRule = Join-Path $codexDir 'AGENTS.md'
        Update-ManagedRuleFile -RuleSource $ruleSource -DestFile $codexRule
        Write-Host "  [Codex] Global rule synced -> $codexRule" -ForegroundColor Green
    }
}

if ($enableClaude) {
    $claudeDir = Join-Path $HOME '.claude'
    if ((Test-Path -LiteralPath $claudeDir) -or ($agents -contains 'claude')) {
        $claudeSkillsRoot = Join-Path $claudeDir 'skills'
        $claudeBackupRoot = Join-Path $claudeDir '.skill-backups'
        $n = Sync-SkillDir -SourceDir $skillsSource -DestSkillsRoot $claudeSkillsRoot -BackupRoot $claudeBackupRoot -CopyMode $useCopy
        $claudeRule = Join-Path $claudeDir 'CLAUDE.md'
        Update-ManagedRuleFile -RuleSource $ruleSource -DestFile $claudeRule
        Write-Host "  [Claude Code] $n skills $modeLabel -> $claudeSkillsRoot" -ForegroundColor Green
        Write-Host "  [Claude Code] Global rule synced -> $claudeRule" -ForegroundColor Green
    } else {
        Write-Host "  [Claude Code] Skipped (~/.claude not found; set AGY_SKILLS_AGENTS=claude to force)" -ForegroundColor DarkGray
    }
}

Write-Host 'Done! Restart any open Codex / Claude sessions to pick up new skills.' -ForegroundColor Green
