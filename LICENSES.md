# Licensing and asset provenance

Bandit SOMA Integration combines original Bandit tooling, Bandit visual and robot-description assets, and an upstream runtime that is installed separately. **Do not assume every file in this repository is covered by the root MIT license.**

## Bandit-authored code and documentation — MIT

The root [MIT license](LICENSE) applies to Bandit-authored source code, installation and validation tools, GitHub configuration, and original repository documentation (e.g. `scripts/`, `tests/`, `docs/`, `.github/`, `README.md`, `CONTRIBUTING.md`), unless a file specifies otherwise.

## Robot model, URDF, meshes and textures — rights review required

Files under `assets/robotics/banditteam/bandit/` contain a mixed robot description: RP1-derived mechanical geometry/URDF and modified or Bandit-created visual parts (head, chest, tail and textures). The root MIT license **does not purport to relicense any third-party robot model or other third-party assets**. The rights holder's existing license and notices continue to apply, including to modified or converted formats.

**Required before declaring a complete asset license:**

1. Document the exact originating RoboParty repository and revision for the 24-DoF URDF and each mechanical `.STL`, including any licenses and copyright notices applicable to those files at that revision.
2. Verify whether the original RP1 assets came from `Roboparty/rp1_description`, `Roboparty/RP1_hardware`, or another source. The older `rp1_description` source is public but does not presently display a clear LICENSE file; the newer `RP1_hardware` repository uses CERN-OHL-W-2.0 for hardware designs. **Do not presume the newer license retroactively covers all older assets.**
3. Confirm ownership or license rights for Bandit's original head, chest, tail and texture atlas, including any external design contributions.
4. Preserve original copyright, attribution and modification notices, and add the relevant upstream license text(s) with path-specific scopes once identified.
5. Review whether redistribution, modification and commercial deployment impose further conditions. Obtain permission where the source license cannot be established.

These assets are publicly accessible in this repository, but their publication alone does not establish new rights to reuse them under MIT. Please ask the maintainers about asset licensing before redistributing them as part of another product.

## NVIDIA SOMA and example motion files — not bundled

This repository references but does not redistribute the NVIDIA SOMA Retargeter code. NVIDIA-authored SOMA source code is licensed under Apache-2.0 by NVIDIA; consult the upstream [license](https://github.com/NVIDIA/soma-retargeter/blob/main/LICENSE) and any dependency notices.

NVIDIA's bundled example motion files (`assets/motions/bvh/`, `assets/motions/optimizer/`, `assets/motions/csv/`) are governed by a **separate NVIDIA Sample Data Evaluation License**; they are not MIT or Apache-2.0. They are obtained from NVIDIA's upstream repository and must not be treated as freely redistributable Bandit motion assets.

## Community-submitted motion files

Contributors must identify who created a submitted BVH/CSV, the original source, licensing/permissions and any necessary consent. Do not upload paid or third-party motion libraries without rights to redistribute them. For community motion contributions, an explicit license and provenance statement is required before merging.

## Names and marks

The open-source software license does not itself grant trademark rights to the Bandit or NVIDIA names, logos or brands.

**Status:** Code/documentation licensing specified; robot-asset license reconciliation remains open. This notice should be updated as provenance is verified, with review by qualified counsel before commercial distribution or hardware sales.
