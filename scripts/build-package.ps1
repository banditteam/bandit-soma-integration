param(
    [Parameter(Mandatory = $true)]
    [string]$SourceBanditRegistration,
    [string]$SomaPath = (Join-Path $env:USERPROFILE 'Desktop\soma-retargeter')
)
$ErrorActionPreference = 'Stop'

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$src = (Resolve-Path $SourceBanditRegistration).Path
$dest = Join-Path $repo 'assets\robotics\banditteam\bandit'
if (Test-Path $dest) { throw "Destination already exists: $dest. Make a backup before rebuilding." }

$manifestFile = Join-Path $src 'manifest.json'
$urdfFile = Join-Path $src 'desc\bandit_soma.urdf'
$configDir = Join-Path $src 'configs'
foreach ($needed in @($manifestFile, $urdfFile, $configDir)) {
    if (-not (Test-Path $needed)) { throw "Missing source: $needed" }
}
$manifest = Get-Content -LiteralPath $manifestFile -Raw | ConvertFrom-Json
if ($manifest.name -ne 'bandit') { throw 'Manifest is not for bandit.' }
if (-not $manifest.retarget_configs.soma) { throw 'Saved SOMA retargeter config missing in manifest. Open Robot Configurator > Save Configs first.' }
$configPath = Join-Path $src ($manifest.retarget_configs.soma.Replace('/', '\'))
if (-not (Test-Path $configPath)) { throw "Retargeter config not found: $configPath" }
$configFiles = @(Get-ChildItem -LiteralPath $configDir -Filter '*.json' -File)
if ($configFiles.Count -lt 3) { throw 'Expected saved scaler, retargeter and post-processing JSON files (at least three). Click Save Configs in SOMA.' }

[xml]$urdf = Get-Content -LiteralPath $urdfFile -Raw
if (@($urdf.SelectNodes('//joint[@type="revolute"]')).Count -ne 24) { throw 'Unexpected joint count: not 24 revolute joints.' }

# Validate all relative URDF geometry and texture references before copying.
$references = @()
foreach ($node in $urdf.SelectNodes('//mesh | //visual/material/texture')) {
    $filename = $node.GetAttribute('filename')
    if ($filename) { $references += $filename }
}
$references = @($references | Sort-Object -Unique)
foreach ($filename in $references) {
    if ($filename -match '^(package://|https?://|[A-Za-z]:|/)') { throw "Non-portable URDF asset reference: $filename" }
    $itemPath = Join-Path (Join-Path $src 'desc') ($filename.Replace('/', '\'))
    if (-not (Test-Path $itemPath)) { throw "URDF asset missing: $itemPath" }
}
if (@($urdf.SelectNodes('//visual/material/texture')).Count -lt 3) {
    throw 'Expected explicit URDF textures for head, chest and tail. Ensure you copied the working textured version.'
}

New-Item -ItemType Directory -Path (Join-Path $dest 'desc') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $dest 'configs') -Force | Out-Null
Copy-Item -LiteralPath $manifestFile -Destination (Join-Path $dest 'manifest.json')
Copy-Item -LiteralPath $urdfFile -Destination (Join-Path $dest 'desc\bandit_soma.urdf')
Copy-Item -Path (Join-Path $configDir '*.json') -Destination (Join-Path $dest 'configs')
foreach ($filename in $references) {
    $relative = $filename.Replace('/', '\')
    $from = Join-Path (Join-Path $src 'desc') $relative
    $to = Join-Path (Join-Path $dest 'desc') $relative
    New-Item -ItemType Directory -Path (Split-Path -Parent $to) -Force | Out-Null
    Copy-Item -LiteralPath $from -Destination $to
}
# Save the precise locally tested NVIDIA revision for a reproducible checkout.
if (Test-Path (Join-Path $SomaPath '.git')) {
    $sha = (& git -C $SomaPath rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0) { throw 'Could not read NVIDIA SOMA commit.' }
    Set-Content -LiteralPath (Join-Path $repo 'SOMA_UPSTREAM_COMMIT.txt') -Value $sha -Encoding Ascii
    Write-Host "Pinned SOMA upstream revision: $sha" -ForegroundColor Cyan
} else {
    Write-Warning 'SOMA git checkout not found; no upstream revision recorded. Pin it manually before publishing.'
}
Write-Host "Created Bandit package at: $dest" -ForegroundColor Green
Write-Host "Copied $($references.Count) URDF-referenced unique assets and $($configFiles.Count) configuration files."
Write-Host 'Next: run scripts/smoke-test.ps1 against a clean installation.'
