param(
    [string]$SomaPath = (Join-Path $env:USERPROFILE 'Desktop\soma-retargeter')
)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$src = Join-Path $repo 'assets\robotics\banditteam\bandit'
$dst = Join-Path $SomaPath 'assets\robotics\banditteam\bandit'
if (-not (Test-Path (Join-Path $SomaPath 'app\bvh_to_csv_converter.py'))) {
    throw "Not a SOMA checkout: $SomaPath. Clone NVIDIA/soma-retargeter and run uv sync first."
}
if (-not (Test-Path (Join-Path $src 'manifest.json'))) {
    throw "Bandit assets missing from integration repo: $src"
}
$pin = Join-Path $repo 'SOMA_UPSTREAM_COMMIT.txt'
if (Test-Path $pin) {
    $expected = (Get-Content $pin -TotalCount 1).Trim()
    $actual = (& git -C $SomaPath rev-parse HEAD).Trim()
    if ($actual -ne $expected) {
        Write-Warning "SOMA revision differs. Tested: $expected; installed: $actual. Interfaces may have changed."
    }
}
if (Test-Path $dst) {
    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backups = Join-Path $SomaPath "bandit-integration-backups\$timestamp"
    New-Item -ItemType Directory -Path $backups -Force | Out-Null
    Copy-Item -LiteralPath $dst -Destination (Join-Path $backups 'bandit') -Recurse -Force
    Write-Host "Backed up existing Bandit target to: $backups" -ForegroundColor Yellow
}
New-Item -ItemType Directory -Path $dst -Force | Out-Null
Copy-Item -Path (Join-Path $src '*') -Destination $dst -Recurse -Force
Write-Host "Installed Bandit registration into SOMA: $dst" -ForegroundColor Green
Write-Host 'Run scripts/smoke-test.ps1, then scripts/launch.ps1.'
