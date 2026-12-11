# Bandit × NVIDIA SOMA Retargeter

**Record a human movement. Retarget it to Bandit. Preview, experiment, and share what you build.**

Bandit is a community-built humanoid robot designed to evolve through shared experimentation. This integration brings **Bandit's textured 24-degree-of-freedom RP1.3.2 model** into [NVIDIA SOMA Retargeter](https://github.com/NVIDIA/soma-retargeter), so contributors can turn *SOMA-compatible* human motion into robot joint trajectories without manually animating every joint.

**Bring your own motion:** select any **SOMA-compatible BVH file** from your computer using **BVH Motion → Load**, retarget it to Bandit, and save the robot animation as CSV. **NVIDIA sample motions are optional first-run examples, not the only supported input.** See [Bring Your Own BVH](docs/bring-your-own-bvh.md).

**Bandit SOMA is a starting point, not a finished motion-control system.** Generated animations are **kinematic**. A motion that looks good in the viewer is **not** proof that Bandit can execute it safely or balance on physical hardware.

## What Can You Build?

- **Expressive motions** — Retarget waving, dancing, gestures, turns, and other human movements to Bandit.
- **Motion experiments** — Compare the human source with Bandit's retargeted joint motion.
- **Retargeting improvements** — Refine reference poses, limb mapping, scaling, foot contact, and motion quality.
- **Reusable motion exports** — Save and study robot-motion CSVs for future animation and controller projects.
- **Visual improvements** — Help make the textured robot and motion previews clearer and more reliable.
- **Community tools** — Improve setup scripts, tests, motion validation, and documentation.

Your first contribution can be a reproducible test, a mapping improvement, a new tutorial, or an expressive motion with clear provenance. You don't need to build a full control policy to contribute.

## What's Included?

| Component | Description |
| --- | --- |
| **Bandit robot model** | 24-DoF URDF, 3D mechanical meshes, custom head/chest/tail, and texture atlas. |
| **SOMA registration** | `manifest.json` and saved scaler, retargeter, and post-processing configurations. |
| **Installer** | Copies Bandit's registration into a separate NVIDIA SOMA checkout. |
| **Launcher** | PowerShell wrapper and Python runner open NVIDIA's viewer with the tested Warp MathDx compatibility fallback. |
| **Validation tools** | Check that the robot, textures, mappings, and registry are discoverable. |
| **Documentation** | First motion, BVH compatibility, troubleshooting, and contribution guidance. |

**Not bundled:** NVIDIA SOMA's own Python code, NVIDIA's example BVH motions, trained physical robot policies, and arbitrary video-to-BVH conversion tools. These are separate from our integration.

## How It Works

```text
SOMA-compatible human animation (.bvh)
                  |
                  v
        NVIDIA SOMA Retargeter
                  |
        Bandit's robot registration
        (URDF, mapping, scale, IK)
                  |
                  v
       Bandit kinematic animation
                  |
                  v
        Robot motion export (.csv)
```

A `.bvh` stores a skeleton and movement over time. SOMA converts that *human* movement into Bandit's joint-space animation. A `.csv` stores the resulting *robot* motion; it is **not another BVH** and it is not a ready-to-deploy balance controller.

## System & GPU Requirements

| Requirement | Details |
| --- | --- |
| Operating system | Windows 10/11 or Linux x86-64; **our automation scripts are PowerShell/Windows-first**. |
| NVIDIA GPU | Maxwell generation or newer per upstream documentation. |
| NVIDIA driver | 545 or newer, CUDA 12-compatible. |
| Python | Python 3.12, managed through [`uv`](https://docs.astral.sh/uv/). |
| Prerequisites | Git, Git LFS, `uv`, internet access, and disk space for binary assets. |
| CUDA Toolkit | No separate local CUDA Toolkit installation required for the standard upstream setup. |
| VRAM | NVIDIA does not publish a universal minimum for this workflow; capacity depends on model and motion. |

**Locally validated:** NVIDIA GTX 1060 (Pascal, 6 GB VRAM, `sm_61`), Warp 1.16.0 and CUDA 12.7-capable driver. The walking sample retargeted successfully **with MathDx GEMM and solver fallbacks disabled** through our launcher. This is a tested configuration, **not a claim that all 6 GB cards are supported**.

Check your GPU and tools:

```powershell
nvidia-smi
git --version
git lfs version
uv --version
```

For upstream requirements and Linux setup, see [NVIDIA's installation guide](https://github.com/NVIDIA/soma-retargeter/blob/main/documentation/installation.md).

## Getting Started — Windows (PowerShell)

### 1. Clone both repositories

Use a fresh workspace so Bandit does not modify any existing SOMA or robotics setup.

```powershell
$workspace = Join-Path $env:USERPROFILE 'Desktop\bandit-soma-demo'
New-Item -ItemType Directory -Path $workspace -Force | Out-Null
Set-Location $workspace

git lfs install
git clone https://github.com/banditteam/bandit-soma-integration.git
git clone https://github.com/NVIDIA/soma-retargeter.git

git -C .\bandit-soma-integration lfs pull
```

### 2. Install the tested NVIDIA revision

The integration pins the upstream Git revision used to develop Bandit's configuration. We recommend that revision for the first test rather than whatever happens to be newest on NVIDIA's `main` branch.

```powershell
$pin = (Get-Content .\bandit-soma-integration\SOMA_UPSTREAM_COMMIT.txt -TotalCount 1).Trim()
git -C .\soma-retargeter checkout $pin
git -C .\soma-retargeter lfs pull

Push-Location .\soma-retargeter
uv sync
Pop-Location
```

### 3. Install Bandit and run the structural tests

```powershell
$soma = Join-Path $workspace 'soma-retargeter'
$integration = Join-Path $workspace 'bandit-soma-integration'

powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\install.ps1" -SomaPath $soma
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\smoke-test.ps1" -SomaPath $soma
```

The smoke test checks paths, configuration and robot discovery. **It does not replace the interactive motion retargeting test.**

### 4. Locate NVIDIA's BVH example motions

The example BVH motions are in your **NVIDIA SOMA checkout**, not in this Bandit repository:

```text
bandit-soma-demo/
├── bandit-soma-integration/          # Bandit model, mappings, installers
└── soma-retargeter/
    ├── assets/
    │   ├── motions/
    │   │   └── bvh/
    │   │       └── Neutral_walk_forward_002__A057.bvh
    │   └── robotics/
    │       └── banditteam/bandit/   # Installed Bandit registration
    └── app/bvh_to_csv_converter.py
```

List the available motion files:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\list-motions.ps1" -SomaPath $soma
```

If the example is missing, re-run `git -C "$soma" lfs pull`. The upstream motion data is governed by a separate **NVIDIA Sample Data Evaluation License**; download it from NVIDIA instead of copying it into Bandit.

### 5. Launch SOMA and make Bandit walk

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\launch.ps1" -SomaPath $soma
```

In the **BVH to CSV Converter** window:

1. Under **Robot Options**, choose **`bandit`** (Reload if it is not listed).
2. Under **BVH Motion**, click **Load**.
3. Choose `soma-retargeter/assets/motions/bvh/Neutral_walk_forward_002__A057.bvh`.
4. Verify that the human source displays correctly, then click **Retarget**.
5. Watch textured Bandit reproduce the walk. Under **CSV Motion**, click **Save** and save to a writable folder as `bandit_first_walk.csv`.
6. Use **CSV Motion → Load** to replay your saved robot trajectory.

The first run may compile GPU kernels, so let the retarget complete without repeatedly pressing the button. A recognizable walk and a saved/reloaded CSV are the end-to-end acceptance criteria.

**Detailed walkthrough:** [Your first Bandit retarget](docs/first-retarget.md).

## Bring Your Own Motion

**The intended use is your own human motion.** The **BVH Motion → Load** file picker accepts a local file from **any folder**; it does not require a motion to be included with this repository or with NVIDIA's samples. Choose `bandit`, load your BVH, verify the yellow human, click **Retarget**, and **CSV Motion → Save**.

**Supported input:** A `.bvh` compatible with NVIDIA's **SOMA human skeleton**. Arbitrary BVH files from other motion-capture tools are **not interchangeable**: changing an FBX to BVH does not convert the underlying skeleton. An incompatible skeleton may appear stretched or misaligned. This is a local file-picker workflow, not a hosted video/BVH upload platform.

Use `scripts/check-bvh.py` for an optional structural comparison with an upstream SOMA reference. A matching hierarchy does not prove all rotations, coordinates or scales are valid.

**[Bring Your Own BVH — full contributor guide](docs/bring-your-own-bvh.md)** explains the workflow, the optional check and current limitations.

NVIDIA's included walk is an **optional first-run sanity check**, subject to its own license; original contributions should use motions the contributor is entitled to share. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Validate and Improve Motions

The first walking result is a **working experimental baseline**, not a fully tuned retarget. The reference/zero pose, human scale, root translation and stride length can still be improved. Distorted joints or sliding feet should be documented and measured before describing a motion as validated.

To validate a clean installation: use the steps above in a new directory; ensure the smoke test passes; then retarget the bundled walking BVH, save a CSV and reload it. See [troubleshooting](docs/troubleshooting.md) for GPU, LFS, texture and BVH issues.

## Repository Structure

```text
bandit-soma-integration/
├── assets/robotics/banditteam/bandit/
│   ├── manifest.json
│   ├── desc/
│   │   ├── bandit_soma.urdf
│   │   └── meshes/               # DAE, STL and texture resources (Git LFS)
│   └── configs/                 # Saved SOMA scaler/IK/postprocessing JSON
├── scripts/
│   ├── install.ps1
│   ├── launch.ps1
│   ├── run_soma.py
│   ├── check-bvh.py
│   ├── smoke-test.ps1
│   ├── build-package.ps1
│   └── list-motions.ps1
├── tests/
│   ├── validate_bandit.py
│   └── check_registry.py
├── docs/
│   ├── first-retarget.md
│   ├── bring-your-own-bvh.md
│   └── troubleshooting.md
├── CONTRIBUTING.md
├── SOMA_UPSTREAM_COMMIT.txt
└── README.md
```

The canonical `bandit_soma.urdf` in this repository is a **SOMA-specific registered model**, not a replacement for the physical robot's primary description or standalone MuJoCo model.

## Current Status & Limitations

| Feature | Status |
| --- | --- |
| Bandit 24-DoF URDF in SOMA | Working locally |
| Corrected head/chest/tail positions and textures | Working locally |
| Human-to-Bandit joint mappings | Saved; calibration remains experimental |
| Known-good NVIDIA walking BVH | Successfully retargeted locally |
| Joint-motion CSV export | Successfully demonstrated locally |
| Automated file/registry checks | Included |
| Clean third-party installation | **Must be verified separately** |
| Physics-stable walking and sim-to-real deployment | **Not provided here** |
| Generic video/FBX/Rokoko to SOMA BVH conversion | Not provided |

This integration uses a kinematic motion preview. For physical controllers, simulation and ONNX policies, see [Bandit Robotics](https://github.com/banditteam/bandit-robotics).

## How to Contribute

We welcome improvements to motion mappings, robot calibration, examples, tests, documentation and tooling. A contribution is especially useful when it includes a reproducible input and result, motion provenance, and the exact upstream SOMA revision.

1. Fork the repo or create a branch.
2. Reproduce a test using the pinned SOMA version.
3. Make one focused change and record what changed.
4. Run `smoke-test.ps1`; if relevant, retarget a known-good BVH and save a new CSV.
5. Open a pull request including before/after screenshots or a short capture and the test outcome.

Read [CONTRIBUTING.md](CONTRIBUTING.md) for motion submissions, licensing, reproducibility and pull request requirements.

## The Bandit Ecosystem

- [**Bandit Robotics**](https://github.com/banditteam/bandit-robotics) — MuJoCo, motion policies, controllers and locomotion.
- [**Bandit Description**](https://github.com/banditteam/bandit-description) — robot description and geometry resources.
- [**Bandit Motion Studio**](https://github.com/banditteam/bandit-motion-studio) — community motion authoring and composition.
- [**Bandit SimArena Integration**](https://github.com/banditteam/bandit-simarena-integration) — browser-based articulated scene integration.
- [**NVIDIA SOMA Retargeter**](https://github.com/NVIDIA/soma-retargeter) — upstream retargeter and sample BVH files.

## Credits & Licensing

NVIDIA SOMA Retargeter is developed by NVIDIA and distributed separately under Apache-2.0. Its bundled sample motion files have **separate licensing terms**. This repository does **not** redistribute those examples or NVIDIA's full source tree.

Bandit's RP1-derived geometry, custom assets and textures may have their own redistribution conditions. **Do not assume the code license automatically covers every mesh, texture, or contributed motion.** Maintainers should verify the rights and license notices before publishing new assets or creating a blanket repository license.

**Build it. Move it. Make it yours.**
## License and Third-Party Assets

Bandit-authored installation scripts, tests and documentation are released under the [MIT License](LICENSE). **This does not automatically cover every asset in the repository.** Bandit's registered robot package includes RP1-derived geometry and custom Bandit visual parts whose individual redistribution terms must be verified. See [LICENSES.md](LICENSES.md) for asset provenance, upstream license references and outstanding checks.

NVIDIA SOMA is an external dependency licensed by NVIDIA; its example BVH/CSV data has separate evaluation-only terms and is **not distributed by Bandit**. Community-submitted motions must include clear ownership and redistribution permission.

## How to Contribute

Start in [GitHub Discussions](https://github.com/banditteam/bandit-soma-integration/discussions) for questions, ideas and demos; use [Issues](https://github.com/banditteam/bandit-soma-integration/issues) for bugs and planned improvements; use [Pull Requests](https://github.com/banditteam/bandit-soma-integration/pulls) to submit working code, configuration improvements, tutorials and motion contributions. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and include tested commands plus asset/motion licensing information with your PR.

