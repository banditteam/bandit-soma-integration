param(
    [string]$SomaPath = (Join-Path $env:USERPROFILE 'Desktop\soma-retargeter')
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$package = Join-Path $SomaPath 'assets\robotics\banditteam\bandit'
$validator = Join-Path $repo 'tests\validate_bandit.py'
if (-not (Get-Command uv -ErrorAction SilentlyContinue)) { throw 'uv not found in PATH.' }
if (-not (Test-Path $package)) { throw 'Bandit not installed in SOMA. Run scripts/install.ps1 first.' }
Push-Location $SomaPath
try {
    Write-Host 'Checking mesh paths, textures, URDF and retarget configurations...' -ForegroundColor Cyan
    & uv run python $validator $package
    if ($LASTEXITCODE -ne 0) { throw 'Static package validation failed.' }
    Write-Host 'Checking SOMA robot discovery...' -ForegroundColor Cyan
    & uv run python (Join-Path $repo 'tests\check_registry.py')
    if ($LASTEXITCODE -ne 0) { throw 'SOMA registry discovery failed.' }
    Write-Host 'PASS: Static assets, configuration and robot discovery.' -ForegroundColor Green
    Write-Host 'NEXT: Open viewer, select Bandit, load a SOMA BVH, Retarget and Save CSV. This is the real GPU smoke test.'
} finally {
    Pop-Location
}
