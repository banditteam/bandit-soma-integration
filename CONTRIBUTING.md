# Contributing to Bandit × NVIDIA SOMA

**Bring a movement. Improve the retargeting. Help Bandit learn.**

Bandit is a community-built humanoid, and this repository makes it possible to turn **SOMA-compatible human motion** into **kinematic animations for Bandit's textured 24-DoF model**.

We welcome contributions from motion creators, animators, robotics researchers, developers, students, and first-time open-source contributors. You don't need to write a robot controller to help: a clearly documented experiment, a useful bug report, a better reference pose, or a new original motion can make a difference.

> **Scope:** This project integrates Bandit with [NVIDIA SOMA Retargeter](https://github.com/NVIDIA/soma-retargeter). It is not a hosted motion-upload platform or a validated physical robot controller. A motion that looks correct in SOMA is **not** proof that it is dynamically stable or safe on real hardware.

## 1. Ways to contribute

| I want to… | Start here |
| --- | --- |
| Ask a question, share a video, or discuss an experiment | [Discussions](https://github.com/banditteam/bandit-soma-integration/discussions) |
| Propose a dance, gesture, or other motion | [Motion contribution form](https://github.com/banditteam/bandit-soma-integration/issues/new/choose) |
| Report a broken installation, unexpected pose, or retargeting error | [Bug report form](https://github.com/banditteam/bandit-soma-integration/issues/new/choose) |
| Find an engineering or documentation task | [Open Issues](https://github.com/banditteam/bandit-soma-integration/issues), especially `help wanted` |
| Submit working code, configs, documentation, or appropriately licensed motion files | [Pull Requests](https://github.com/banditteam/bandit-soma-integration/pulls) |

**Good places to start:** zero-pose calibration, human-to-robot mapping, walking and foot-contact quality, SOMA-compatible BVH examples, skeleton conversion, install tooling, Linux support, visual alignment, tests, and tutorials.

Before starting a large change, search existing Issues and Discussions. For a significant model or architecture change, open an Issue first so the approach can be discussed.

## 2. Choose the right contribution path

### Share an idea or demo — Discussions

Use **Discussions** to show a motion preview, ask for help, compare retargeting results, or suggest an experiment. A video, screenshot, or written description is enough to get the conversation started.

A Discussion does not change the repository and does not require a completed BVH file.

### Propose a motion — Issue

Use **New Issue → Propose a motion contribution** to describe an original or properly licensed movement you would like Bandit to perform.

Include its name, intended movement, source/creator, what you are permitted to share, and a video or screenshot if available. State whether you have an idea, a demo, a SOMA-compatible BVH, or an exported robot CSV.

**You do not need a finished retarget to propose a motion.**

An Issue tracks the proposal; it does **not** upload or merge a motion into Bandit automatically.

### Submit an implementation — Pull Request

Use a **Pull Request (PR)** for code, calibration settings, documentation, approved motion files, or other changes ready for maintainer review.

Contributors normally work in a fork and propose their changes to Bandit's `main` branch.

**A PR is reviewed before it is merged; please do not push directly to `main`.**

If your PR addresses an Issue, reference it in the description (for example, `Closes #2` when it completely resolves that Issue).

## 3. Getting started with Bandit SOMA

Read the [README](README.md#getting-started--windows-powershell) for the full installation instructions and [Bring Your Own BVH](docs/bring-your-own-bvh.md) for external motion files.

**Prerequisites for the tested Windows workflow:** Git, Git LFS, `uv`/Python 3.12, and an NVIDIA GPU compatible with the upstream SOMA runtime.

The repository's pinned upstream revision is recorded in `SOMA_UPSTREAM_COMMIT.txt`.

In Windows PowerShell, create a workspace and clone both projects:

```powershell
git lfs install
git clone https://github.com/banditteam/bandit-soma-integration.git
git clone https://github.com/NVIDIA/soma-retargeter.git

$integration = (Resolve-Path .\bandit-soma-integration).Path
$soma = (Resolve-Path .\soma-retargeter).Path

$pin = (Get-Content "$integration\SOMA_UPSTREAM_COMMIT.txt" -TotalCount 1).Trim()
git -C $integration lfs pull
git -C $soma checkout $pin
git -C $soma lfs pull

Push-Location $soma
uv sync
Pop-Location

powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\install.ps1" -SomaPath $soma
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\smoke-test.ps1" -SomaPath $soma
powershell -NoProfile -ExecutionPolicy Bypass -File "$integration\scripts\launch.ps1" -SomaPath $soma
```

The smoke test checks the model, assets, saved configurations, and SOMA robot discovery.

**It does not run a GPU motion retarget or physics validation.** The interactive viewer is the end-to-end motion test.

The installer, smoke test, and launcher are currently Windows/PowerShell-first. Cross-platform tooling is a welcome contribution; Linux users can also consult NVIDIA's own installation documentation.

## 4. Bring your own motion

Bandit is **not limited to NVIDIA's sample animations**.

In the SOMA viewer:

1. Select **`bandit`** under Robot Options.
2. Choose **BVH Motion → Load** and select your own `.bvh` from any folder on your computer.
3. Check that the human skeleton and animation look correct.
4. Click **Retarget** and inspect Bandit's movement.
5. Select **CSV Motion → Save** to export the robot joint trajectory; optionally **CSV Motion → Load** to replay it.

**Compatibility matters:** SOMA expects a specific human skeleton structure and motion conventions. An arbitrary BVH, including one exported from another mocap application, may not work without skeleton conversion.

The optional `scripts/check-bvh.py` can flag some structural mismatches, but does not guarantee correct axes, rest pose, scale, or results.

See [the full BVH compatibility guide](docs/bring-your-own-bvh.md).

The NVIDIA walking example is useful as a first-run reference only; contributors are encouraged to work with their own authorized motion data.

### What to include with a motion contribution

- **Motion:** Name, purpose, expected visual result, and whether the submission is a proposal, BVH, or robot CSV.
- **Origin and rights:** Creator, source URL if relevant, license or explicit permission, attribution, and consent where people were recorded.
- **Technical details:** Human skeleton/format, frame rate, number of frames or duration, any conversion steps, and relevant mapping/configuration changes.
- **Reproduction:** Bandit integration revision, pinned/used SOMA revision, OS, GPU, and clear steps to reproduce.
- **Evidence:** Screenshot or short video; mention misalignment, foot slip, incorrect rotations, or other limitations.

**Do not commit third-party motion files without redistribution rights.**

If you can demonstrate a motion but cannot redistribute the source BVH, share a preview and an upstream link or instructions instead.

Do not upload NVIDIA's separately licensed sample motion data to this repository.

## 5. Contributing code, mappings, or documentation

1. **Choose an Issue** or open one to describe your planned change.
2. **Fork** `banditteam/bandit-soma-integration` on GitHub and clone your fork. Maintainers with write access may use a feature branch in the organization repository.
3. Create a short, descriptive branch such as `fix/walk-zero-pose`, `feat/linux-launcher`, or `docs/bvh-troubleshooting`.
4. Keep the change focused; document affected files and behavior.
5. Run relevant validation and record your results.
6. Push to your fork/branch and open a PR against `banditteam/bandit-soma-integration:main`.
7. Respond to review feedback. Maintainers merge accepted contributions.

For a fork-based workflow, a typical start is:

```bash
git clone https://github.com/YOUR_USERNAME/bandit-soma-integration.git
cd bandit-soma-integration
git switch -c fix/describe-your-change
```

When changing the robot model or retargeter, be explicit about changes to joint/link names, joint order, URDF origins, textures, scaling, human mappings, zero pose, optimization weights, output units, and dependencies.

Keep the existing **24-DoF Bandit target** intact unless the PR intentionally proposes a separately versioned robot variant.

Do not mix major robot-architecture replacements with unrelated documentation fixes.

## 6. Tests and PR checklist

Before opening a PR, run the checks that apply to your change:

- [ ] **Static validation:** Installation and `scripts/smoke-test.ps1` pass with the pinned SOMA checkout, or limitations are explained.
- [ ] **Visuals:** Bandit's head, chest, tail, and textures still appear correctly, if affected.
- [ ] **Motion:** For retargeting changes, a known-good compatible BVH still retargets, exports to CSV, and reloads.
- [ ] **Before/after evidence:** Include screenshots, a video, logs, or comparative observations when useful.
- [ ] **Reproducibility:** Identify OS, GPU/driver, the integration revision, SOMA revision, and test inputs.
- [ ] **Assets:** Binary additions use Git LFS where appropriate; provenance and licensing are documented.
- [ ] **Documentation:** Update the README/guides when behavior or setup changes.
- [ ] **Safety:** No claim that a kinematic preview proves physical stability or hardware safety.
- [ ] **Clean changes:** No credentials, local absolute paths, large throwaway exports, or private recordings.

**No GPU?** Documentation, tooling, and other clearly scoped contributions are still welcome.

State which tests you completed and which you could not run. Please never mark an unperformed test as passed.

Our [Pull Request template](.github/PULL_REQUEST_TEMPLATE.md) asks for the change, validation, environment, motion provenance, and limitations. Fill it in rather than deleting it.

## 7. Licensing and permission requirements

Bandit-authored code and documentation in this repository are covered by the root **MIT license**, subject to the scope described in [LICENSES.md](LICENSES.md).

**That MIT license does not automatically cover every bundled robot mesh, texture, upstream asset, or submitted motion.**

- **NVIDIA SOMA:** Installed separately; NVIDIA-authored code and its example data have distinct licensing terms. Do not copy NVIDIA evaluation-only BVHs into this repository.
- **RP1-derived model assets:** Mechanical asset provenance and applicable third-party rights are still being reconciled. Preserve notices and consult maintainers before redistributing or modifying these assets for publication.
- **Custom Bandit art and community motion:** Include original authorship, applicable permission/license, modifications, and required credit. The right to view or download a file is not necessarily the right to republish it.
- **People in recordings:** Obtain appropriate permission/consent before distributing footage or extracted motion data where required.

Read [LICENSE](LICENSE) and [LICENSES.md](LICENSES.md) before adding third-party content.

If the rights are unclear, open an Issue **without uploading the disputed file**.

## 8. Review, credit, and conduct

We value small, reproducible contributions, constructive technical feedback, and clear attribution.

A maintainer may request changes, additional test evidence, or licensing clarification before merging. Opening an Issue or PR does not guarantee acceptance.

Please be respectful when reviewing someone else's work; describe observable problems and practical fixes.

Credit the original author of motion data, configurations, documentation, and code where applicable.

**Questions?** Start a [Discussion](https://github.com/banditteam/bandit-soma-integration/discussions).

**Ready to contribute?** Explore [open Issues](https://github.com/banditteam/bandit-soma-integration/issues).
