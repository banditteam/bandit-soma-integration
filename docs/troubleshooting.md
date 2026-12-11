# Troubleshooting Bandit × NVIDIA SOMA

Start with the known-good `Neutral_walk_forward_002__A057.bvh` from NVIDIA, then change only one variable at a time.

## The BVH Load button is missing

You probably opened **Robot Configurator** rather than **BVH to CSV Converter**. Launch using:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\launch.ps1 -SomaPath 'C:\path\to\soma-retargeter'
```

## NVIDIA's example BVH files are missing

The Bandit repo ships robot assets and configs, not NVIDIA's motion library. Locate them under `soma-retargeter/assets/motions/bvh/` and retrieve Git LFS files:

```powershell
git -C 'C:\path\to\soma-retargeter' lfs pull
```

If Git LFS is missing, install it and run `git lfs install`. Use the pinned SOMA revision in `SOMA_UPSTREAM_COMMIT.txt` for reproducibility.

## `bandit` is not listed as a robot

Run `scripts/install.ps1` against the intended SOMA directory, followed by `scripts/smoke-test.ps1`. Check that `assets/robotics/banditteam/bandit/manifest.json` exists in NVIDIA's checkout. If the UI offers Reload, use it; otherwise restart the viewer.

## White head, chest or tail

Our SOMA URDF uses **explicit `<visual><material><texture>` references** to `meshes/textures/bandit_head_basecolor.png`. The three custom DAE meshes must remain aligned, and the texture must be present in the installed package. Run `smoke-test.ps1` and `git lfs pull` in the Bandit checkout. Do not re-export/reposition meshes as a first troubleshooting step.

## Retarget crashes with `libmathdx` or `cuBLASDx`

On our GTX 1060 (Pascal, `sm_61`) we encountered a Warp tiled-matrix-multiplication compilation error. The integration's `launch.ps1` disables the MathDx GEMM/solver paths before launching the NVIDIA app. Use that wrapper rather than NVIDIA's default launch command when reproducing our machine's result.

This workaround may not solve unrelated CUDA errors. Check `nvidia-smi`, the driver requirement, VRAM usage and the first error in the terminal.

## The human looks stretched, twisted or enormous

A BVH extension is not a guarantee of skeleton compatibility. NVIDIA SOMA expects its specific human skeleton hierarchy. Ordinary Rokoko/FBX-to-BVH conversions can be **structurally incompatible** even if the motion looks correct in Blender. First verify the upstream sample; only then attempt another skeleton or conversion pipeline.

SOMA viewer display scale and retargeting scale are different concerns. Do not modify the robot's URDF mesh scale merely to make the yellow human appear smaller.

## Bandit walks, but the motion is awkward

The current mapping and zero pose are experimental. Body proportions, pelvic root motion, foot contacts, stride length and the human-to-robot reference offsets all affect the result. Record reproducible input/output files and compare them before changing IK settings. A successful motion preview is not evidence of dynamically stable walking.

## CSV Save is disabled

Retarget must complete, or a previously generated robot CSV must be loaded, before Save becomes available. Look for the initial error in PowerShell if Retarget failed. Save to a writable folder outside the installed source if necessary.

## `uv` is not recognized

Install `uv` using the [official installer](https://docs.astral.sh/uv/getting-started/installation/), open a new PowerShell session, and check `uv --version`. NVIDIA SOMA uses Python 3.12, managed by uv in the documented setup.

## A clean installation works differently from the original desktop

Compare `SOMA_UPSTREAM_COMMIT.txt` with `git -C <soma-path> rev-parse HEAD`, and ensure the Bandit Git LFS assets were downloaded correctly. Run the static validation, then the first-retarget walkthrough. Report both commits, GPU and driver, input BVH and the terminal error in an issue.

Upstream references: [NVIDIA installation](https://github.com/NVIDIA/soma-retargeter/blob/main/documentation/installation.md), [first retarget](https://github.com/NVIDIA/soma-retargeter/blob/main/documentation/first-retarget.md), [troubleshooting](https://github.com/NVIDIA/soma-retargeter/blob/main/documentation/troubleshooting.md).
