# Installs or updates the fullstack-engineering Antigravity plugin globally.
# Works with `irm <url> | iex`. Optional environment variables:
#   AGY_SKILLS_REF     branch or tag to install (default: main)
#   AGY_SKILLS_TARGET  install directory (default: ~/.gemini/config/plugins/fullstack-engineering)
$ErrorActionPreference = 'Stop'

$repo = 'https://github.com/Rakhmatovdev/antigravity-skills.git'
$ref = if ($env:AGY_SKILLS_REF) { $env:AGY_SKILLS_REF } else { 'main' }
$target = if ($env:AGY_SKILLS_TARGET) { $env:AGY_SKILLS_TARGET } else { Join-Path $HOME '.gemini\config\plugins\fullstack-engineering' }

function Invoke-Git {
    git @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') failed with exit code $LASTEXITCODE" }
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
    if (Test-Path $target) {
        $backup = "$target.bak-$(Get-Date -Format 'yyyyMMddHHmmss')"
        Move-Item -LiteralPath $target -Destination $backup
        Write-Warning "Existing non-git folder moved to $backup"
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Write-Host "Installing fullstack-engineering ($ref) into $target ..." -ForegroundColor Cyan
    Invoke-Git clone --quiet --branch $ref $repo $target
}

Write-Host 'Done. Skills and rules are active globally from the next agent turn.' -ForegroundColor Green
