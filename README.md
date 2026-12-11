# Bandit × NVIDIA SOMA Retargeter

Bandit is a community-built humanoid. This repository integrates the **textured 24-DoF Bandit RP1.3.2** robot with [NVIDIA SOMA Retargeter](https://github.com/NVIDIA/soma-retargeter), allowing users to preview **SOMA-compatible human BVH animations** on Bandit and export **robot-motion CSVs**.

> **Experimental kinematics only.** A retargeted motion does not prove dynamic balance, collision safety, or physical robot executability. Validate in a physics simulator before considering hardware use.

## GPU and system requirements

| Requirement | Status |
|---|---|
| OS | Windows 10/11 or Linux x86-64 (scripts provided for Windows PowerShell) |
| GPU | NVIDIA Maxwell-generation or newer |
| Driver | NVIDIA driver **545+**, compatible with CUDA 12 |
| Python | 3.12, installed automatically with `uv` |
| Tools | Git, Git LFS, `uv` |
| Local CUDA Toolkit | Not required by NVIDIA's standard installation |
| VRAM | No official minimum published; do **not** treat 6 GB as a guaranteed minimum |

**Validated by Bandit team:** GTX 1060 (Pascal, 6 GB, compute capability 6.1), Warp 1.16.0, and CUDA 12.7-capable driver. The NVIDIA viewer opened and successfully retargeted a walking BVH after disabling MathDx GEMM and solver optimizations in the launch wrapper. This workaround is tested on that configuration and is not a universal GPU compatibility guarantee.

Sources: [NVIDIA installation requirements](https://github.com/NVIDIA/soma-retargeter/blob/main/documentation/installation.md) and [interactive retargeting documentation](https://github.com/NVIDIA/soma-retargeter/blob/main/documentation/interactive-retargeting.md).

## Windows setup

Open **PowerShell**:

```powershell
git lfs install
git clone https://github.com/banditteam/bandit-soma-integration.git
# Clone NVIDIA upstream in a separate directory (do not copy it into this repo):
git clone https://github.com/NVIDIA/soma-retargeter.git
cd soma-retargeter
git lfs pull
# If provided, use the exact NVIDIA revision previously tested:
$pinFile = '..\bandit-soma-integration\SOMA_UPSTREAM_COMMIT.txt'
if (Test-Path $pinFile) { git checkout (Get-Content $pinFile -TotalCount 1).Trim(); git lfs pull }
uv sync
cd ..
.\bandit-soma-integration\scripts\install.ps1 -SomaPath (Resolve-Path .\soma-retargeter).Path
.\bandit-soma-integration\scripts\smoke-test.ps1 -SomaPath (Resolve-Path .\soma-retargeter).Path
.\bandit-soma-integration\scripts\launch.ps1 -SomaPath (Resolve-Path .\soma-retargeter).Path
```

If PowerShell blocks local scripts, run them using `powershell -ExecutionPolicy Bypass -File .\bandit-soma-integration\scripts\install.ps1 -SomaPath ...`, or adjust your own PowerShell execution policy. Avoid changing machine-wide policy unnecessarily.

### Interactive BVH → Bandit CSV

1. In **Robot Options**, select `bandit` (click Reload if needed).
2. Under **BVH Motion → Load**, choose a **SOMA-compatible** `.bvh` (for example, a demo bundled with the upstream NVIDIA repository).
3. Confirm the source human looks correct, then click **Retarget**.
4. Review the movement, then **CSV Motion → Save** to export a joint trajectory.
5. You can reopen the CSV later via **CSV Motion → Load**.

**Compatibility:** Arbitrary BVH files, including unconverted Rokoko BVH, may have incompatible hierarchies and produce distorted poses. File extension alone does not ensure SOMA compatibility.

**CSV convention:** According to NVIDIA, CSV root translations use **centimeters**, root rotations **degrees**, and robot joint angles **degrees**. The interactive CSV player assumes **120 FPS**. Do not treat these units as MuJoCo-ready values without conversion.

## Source assets and configuration

`assets/robotics/banditteam/bandit/` contains the registered robot model, textures, and three saved JSON configurations. The original Bandit URDF and controllers in the robotics repository are not modified. The custom head, chest, and tail use DAE meshes plus explicit URDF texture references to a shared image atlas.

`SOMA_UPSTREAM_COMMIT.txt` records the upstream revision on which this integration was developed, for reproducibility. Future releases should retest against newer NVIDIA revisions before updating that file.

## Validate the installation

`smoke-test.ps1` checks the JSON manifest, 24 revolute joints, DAE mesh and texture paths, and SOMA's ability to discover the robot. It does **not** prove that retargeting works; the real end-to-end GPU test is to open the viewer, retarget a known-good SOMA BVH, and save and reload a CSV. Check the console for CUDA/Warp errors and inspect foot contact and unnatural joint poses.

## Licensing and credits

NVIDIA SOMA Retargeter is an upstream project under Apache-2.0. This repository **does not redistribute NVIDIA's code or the sample motion dataset**. Before assigning a permissive license to this integration's robot assets, verify the redistribution terms of the RP1-derived mechanical meshes, Bandit-specific textured geometry and texture atlas. The source license of an upstream tool does not automatically apply to third-party motion datasets or hardware meshes.

Original research / framework: [NVIDIA SOMA Retargeter](https://github.com/NVIDIA/soma-retargeter). Robot project: [Bandit](https://github.com/banditteam).
