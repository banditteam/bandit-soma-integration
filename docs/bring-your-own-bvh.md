# Bring Your Own BVH Motion

Bandit is not tied to NVIDIA's example clips. **You can choose any local `.bvh` file that uses the compatible SOMA human skeleton** and generate a Bandit joint animation from it.

## Quick start

1. Complete the repository setup in the [README](../README.md), including `install.ps1` and `smoke-test.ps1`.
2. Launch the viewer using `scripts/launch.ps1` (fixed launcher requires `scripts/run_soma.py` alongside it).
3. In **Robot Options**, select `bandit`.
4. Under **BVH Motion**, click **Load**. Navigate to **your own file anywhere on your computer**, for example `C:\MotionCaptures\my_dance.bvh`. The file does not have to live in `assets/motions/bvh`.
5. Confirm the human skeleton looks normal before pressing **Retarget**.
6. Click **Retarget**. Inspect the resulting Bandit animation.
7. Under **CSV Motion**, click **Save** and choose your output path. Optionally reload that file under **CSV Motion → Load**.

## What "SOMA-compatible" means

BVH is a file format, not a universal skeleton. This version of NVIDIA SOMA expects its **SOMA human skeleton hierarchy**, including compatible bone names, parents, channels, axes, rest pose and scales. Other BVH formats may show stretched limbs or bad rotations even if they look fine in Blender.

An optional **structural preflight** can detect obvious hierarchy/channel mismatches. It is not a guarantee of complete compatibility:

```powershell
$integration = "C:\Path\To\bandit-soma-integration"
$soma = "C:\Path\To\soma-retargeter"
$mine = "C:\MotionCaptures\my_dance.bvh"
$reference = "$soma\assets\motions\bvh\Neutral_walk_forward_002__A057.bvh"

python "$integration\scripts\check-bvh.py" $mine $reference
```

The reference sample belongs to the separate NVIDIA SOMA installation; Bandit does not redistribute the sample motions. For a first functional test, you may load that upstream walk, but **new contributions should use your own licensed motion data**.

## Current scope

- **Supported:** choose a local SOMA-compatible BVH, load and visualize it, retarget it to textured Bandit, export/reload a Bandit CSV.
- **Not yet automated:** ordinary MP4 → human motion, Rokoko/other skeleton → SOMA skeleton conversion, BVH file uploads via a website, batch community submissions, physics validation and physical robot deployment.

The GUI's **Load** action opens a file on the local machine; it is not an online file-upload service. Contributions can include BVH files only when the contributor has rights and consent to share them. See [CONTRIBUTING](../CONTRIBUTING.md).
