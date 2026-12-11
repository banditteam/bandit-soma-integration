# Your first Bandit retarget

This is the minimum repeatable test of the Bandit × NVIDIA SOMA integration. It uses **NVIDIA's own known-good human BVH**, not an arbitrary external motion-capture file.

## Prerequisites

Complete the [README setup](../README.md#getting-started--windows-powershell) first. You need a working NVIDIA SOMA checkout with Bandit installed, and an NVIDIA-compatible GPU/driver.

For the examples below, use the fresh workspace from the main README:

```powershell
$workspace = Join-Path $env:USERPROFILE 'Desktop\bandit-soma-demo'
$soma = Join-Path $workspace 'soma-retargeter'
$integration = Join-Path $workspace 'bandit-soma-integration'
```

If you installed the two repositories elsewhere, adjust `$workspace` accordingly.

## 1 — Check the input BVH

```powershell
$sample = Join-Path $soma 'assets\motions\bvh\Neutral_walk_forward_002__A057.bvh'
Test-Path $sample
```

Expected: `True`.

If missing:

```powershell
git -C $soma lfs pull
```

Run `scripts/list-motions.ps1` from this repository to list other available NVIDIA examples. The input sample comes from NVIDIA's separately licensed example dataset; it should not be copied into this project.

## 2 — Verify the Bandit registration

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\smoke-test.ps1" -SomaPath $soma
```

Expected: a passing static/registry test. This is necessary, but not sufficient, for successful GPU retargeting.

## 3 — Launch the BVH to CSV Converter

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\launch.ps1" -SomaPath $soma
```

Our launcher sets a Warp MathDx compatibility fallback which allowed retargeting on a **GTX 1060 6 GB**. It does not modify the NVIDIA source files.

**Do not launch Robot Configurator for this step.** It is a different application used to edit the robot mappings, not to load BVH animations.

## 4 — Select Bandit and load the human motion

In SOMA's right-hand panel:

1. Open **Robot Options** and select `bandit`.
2. Open **BVH Motion → Load** and choose `Neutral_walk_forward_002__A057.bvh` from the NVIDIA checkout.
3. The human animation should appear; press Play to inspect it.
4. Click **Retarget** in the BVH Motion row.

On first use, NVIDIA Warp may compile a number of kernels. Do not repeatedly click Retarget during processing. The console should report completed retargeting without a Python traceback.

## 5 — Verify robot movement and export

After retargeting, watch the textured Bandit move in the viewer. A recognizable walking movement is the first success criterion; its balance and gait are still experimental.

1. Click **CSV Motion → Save**.
2. Save the output to a writable local folder, for example `Desktop\bandit_first_walk.csv`.
3. Check the file exists and has content:

```powershell
$out = Join-Path $env:USERPROFILE 'Desktop\bandit_first_walk.csv'
Test-Path $out
Get-Item $out | Select-Object Name,Length
Get-Content $out -TotalCount 2
```

4. Use **CSV Motion → Load** in the viewer to reload the saved CSV and replay the animation.

**Do not compare the joint columns directly with NVIDIA's Unitree G1 reference CSV.** Bandit and G1 have different robot joint definitions.

## Acceptance checklist

- [ ] NVIDIA sample BVH exists after Git LFS pull.
- [ ] Bandit registration passes `smoke-test.ps1`.
- [ ] Textured Bandit appears in the converter.
- [ ] Human walking BVH loads without skeletal distortion.
- [ ] Retarget completes without a traceback.
- [ ] Bandit moves in a recognizable walking sequence.
- [ ] A robot-motion CSV can be saved.
- [ ] The saved CSV reloads and plays in SOMA.

This proves a **kinematic retargeting demo**, not physics-stable locomotion or physical hardware readiness.

## What to include when reporting a result

Record the GPU model/VRAM, driver, NVIDIA SOMA Git commit, Bandit integration commit, BVH filename, output CSV filename, and whether you used the MathDx fallback. A screenshot or short capture of the human and Bandit side-by-side is useful for review.

See [troubleshooting](troubleshooting.md) when the viewer fails or the body motion is distorted.
