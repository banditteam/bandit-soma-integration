# Contributing to Bandit SOMA Integration

Bandit is built to evolve through open experimentation. This repository focuses on converting **SOMA-compatible human animations** into **kinematic Bandit movements** and sharing the tooling that makes the process reproducible.

You don't need to be a robotics specialist to contribute. A clear first-run tutorial, a new test case, a better reference pose or a documented bug can help everyone.

## Contributions we welcome

- Better joint correspondences and zero-pose calibration for our 24-DoF robot.
- Improvements to human scaling, robot root motion, contact handling and retargeting quality.
- Packaging, installation scripts, validation tests and GPU compatibility reports.
- Texture, visual-alignment and rendering fixes that preserve mechanical model correctness.
- Original SOMA-compatible motion samples with clear provenance and distribution rights.
- Well-documented integrations with video-to-motion or cross-skeleton conversion workflows.
- Documentation, developer examples and troubleshooting guidance.

**Out of scope for v1:** claiming that retargeted CSVs are stable physical locomotion controllers, assuming any BVH will load, or redistributing third-party motion files without permission.

## Get started

1. Fork or clone the integration repository.
2. Follow [README setup](README.md#getting-started--windows-powershell) and use the pinned NVIDIA SOMA revision.
3. Run the [first retarget tutorial](docs/first-retarget.md) with NVIDIA's provided walking BVH.
4. Create a focused feature branch.
5. Make one change and test it against the baseline.
6. Open a pull request with the details below.

## Motion contributions

For a new motion or retargeting example, include:

| Field | What to provide |
| --- | --- |
| Title / action | Brief name, e.g. `two-arm-wave`. |
| Source | Tool or dataset, author and original link if applicable. |
| Usage rights | License, permission, consent and any attribution requirements. |
| Input representation | SOMA BVH or another format **with conversion steps**. |
| Timing | Frame rate, number of frames, and duration. |
| Robot target | Bandit model version and target SOMA config. |
| Reproduction | Tested commands, SOMA Git revision and integration Git revision. |
| Result | Screenshots/video and optionally the resulting robot CSV. |
| Limitations | Distortion, foot slip, offsets, collisions, or failure cases. |

Do not upload NVIDIA's separately licensed bundled BVHs, arbitrary commercial motion libraries, videos of other people without appropriate rights, or copyrighted material you do not have permission to redistribute. Where direct redistribution is not permitted, link to the upstream source and document how to obtain it legitimately.

The maintainer may ask for a small original reproduction or a linked motion source before merging.

## Retargeting and model changes

Keep Bandit's robot structure stable unless the contribution intentionally updates the target architecture. Explain any changes to:

- Joint ordering or link naming;
- URDF visual origins, materials or texture paths;
- Human-to-robot mapping or zero pose;
- Scale, objective weights or post-processing;
- CSV interpretation and units;
- GPU/runtime dependencies.

Do not silently replace the canonical registration with an unrelated 28/30-DoF RP1 variant. Such changes should be explicit, versioned and tested independently.

## Tests before opening a pull request

- [ ] Static validation passes (`scripts/smoke-test.ps1`).
- [ ] Bandit appears with its head, chest and tail correctly textured.
- [ ] NVIDIA walking BVH still loads correctly.
- [ ] If retargeting logic changed, Retarget completes and CSV Save/Load works.
- [ ] New or changed binary files are correctly tracked via Git LFS.
- [ ] No temporary files, secrets, proprietary recordings or unlicensed source data were committed.
- [ ] README or docs are updated if the contributor workflow changes.

Not every contributor has a compatible GPU. A documentation-only or asset-only PR can explain which manual tests weren't possible. Do not claim tests were run when they weren't.

## Pull request template

```markdown
## What changed

## Why it matters for Bandit

## NVIDIA SOMA revision / Bandit integration revision

## Tests run and results

## Example motion and visual evidence (if relevant)

## Motion/asset provenance and license

## Known issues / follow-up work
```

We value reproducible experiments, careful attribution and clear descriptions of limitations. The project is an open playground for creativity, not a promise that every generated movement is executable on hardware.

