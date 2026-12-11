param(
    [string]$SomaPath = (Join-Path $env:USERPROFILE 'Desktop\soma-retargeter')
)

$ErrorActionPreference = 'Stop'
$motionFolder = Join-Path $SomaPath 'assets\motions\bvh'
$knownExample = Join-Path $motionFolder 'Neutral_walk_forward_002__A057.bvh'

if (-not (Test-Path -LiteralPath $motionFolder -PathType Container)) {
    throw "Could not find NVIDIA SOMA BVH folder: $motionFolder`nClone NVIDIA/soma-retargeter and run git lfs pull."
}

Write-Host "NVIDIA SOMA BVH directory: $motionFolder" -ForegroundColor Cyan
$motions = @(Get-ChildItem -LiteralPath $motionFolder -Filter '*.bvh' -File | Sort-Object Name)
if ($motions.Count -eq 0) {
    Write-Warning 'No .bvh files found. Run: git -C <your-soma-path> lfs pull'
    exit 1
}

$motions | Select-Object Name, @{Name='SizeKB';Expression={[Math]::Round($_.Length / 1KB,1)}} | Format-Table -AutoSize

if (Test-Path -LiteralPath $knownExample -PathType Leaf) {
    $firstLine = Get-Content -LiteralPath $knownExample -TotalCount 1
    if ($firstLine -eq 'version https://git-lfs.github.com/spec/v1') {
        Write-Warning 'Example is still a Git LFS pointer. Run git lfs pull in NVIDIA SOMA.'
        exit 1
    }
    Write-Host "`nRecommended first test: $knownExample" -ForegroundColor Green
} else {
    Write-Warning 'The documented walking example is missing. Check your NVIDIA revision and run git lfs pull.'
}

Write-Host 'Reminder: BVH motions supplied by NVIDIA are separately licensed; Bandit does not redistribute them.'
