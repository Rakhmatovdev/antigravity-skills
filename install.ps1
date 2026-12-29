$ErrorActionPreference = 'Stop'
$target = Join-Path $HOME ".gemini\config\plugins\fullstack-engineering"

if (Test-Path (Join-Path $target ".git")) {
    Write-Host "Updating existing fullstack-engineering plugin..." -ForegroundColor Cyan
    git -C $target pull --ff-only
} else {
    if (Test-Path $target) {
        Remove-Item -Recurse -Force $target
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Write-Host "Installing fullstack-engineering global plugin..." -ForegroundColor Cyan
    git clone https://github.com/Rakhmatovdev/antigravity-skills.git $target
}

Write-Host "Done! Installed globally at: $target" -ForegroundColor Green
