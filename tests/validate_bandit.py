"""Read-only integrity test for a packaged Bandit SOMA registration."""
import json
import re
import pathlib
import sys
import xml.etree.ElementTree as ET


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: python validate_bandit.py PATH_TO_REGISTERED_BANDIT")
        return 2
    root = pathlib.Path(sys.argv[1]).resolve()
    errors = []

    def check(cond, message):
        if not cond:
            errors.append(message)

    manifest_path = root / "manifest.json"
    if not manifest_path.is_file():
        print(f"FAIL: manifest.json missing: {manifest_path}")
        return 1
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
    except (ValueError, OSError) as exc:
        print(f"FAIL: cannot read manifest.json: {exc}")
        return 1
    check(manifest.get("name") == "bandit", "Manifest target name must be 'bandit'")
    urdf_rel = manifest.get("desc", {}).get("urdf_path", "")
    retarget_rel = manifest.get("retarget_configs", {}).get("soma", "")
    check(bool(urdf_rel), "Manifest desc.urdf_path missing")
    check(bool(retarget_rel), "Manifest retarget_configs.soma missing (Save Configs in SOMA)")

    for label, rel in [("URDF", urdf_rel), ("Retargeter config", retarget_rel)]:
        if rel:
            p = root / rel
            check(p.is_file(), f"{label} missing: {p}")
            if p.is_file() and p.suffix == ".json":
                try:
                    cfg = json.loads(p.read_text(encoding="utf-8-sig"))
                    check(bool(cfg), f"{label} is empty JSON")
                except (OSError, ValueError) as exc:
                    errors.append(f"{label} invalid JSON: {exc}")

    config_dir = root / "configs"
    json_configs = list(config_dir.glob("*.json")) if config_dir.is_dir() else []
    check(len(json_configs) >= 3, "Expected at least 3 saved JSON configs (scaler, retargeter, post-processing)")
    for cfg in json_configs:
        try:
            raw = cfg.read_text(encoding="utf-8-sig")
            check(not re.search(r"[A-Za-z]:[\\/]", raw), f"Non-portable absolute Windows path in {cfg.name}")
            json.loads(raw)
        except (OSError, ValueError) as exc:
            errors.append(f"Invalid config {cfg.name}: {exc}")

    if urdf_rel and (root / urdf_rel).is_file():
        path = root / urdf_rel
        try:
            robot = ET.parse(path).getroot()
        except ET.ParseError as exc:
            print(f"FAIL: Cannot parse URDF: {exc}")
            return 1
        joints = [j for j in robot.findall("joint") if j.get("type") == "revolute"]
        check(len(joints) == 24, f"Expected 24 revolute joints; found {len(joints)}")
        required = ["bandit_head_textured.dae", "bandit_chest_plate.dae", "bandit_tail.dae"]
        textures_found = {}
        dae_found = set()
        for link in robot.findall("link"):
            for element in list(link.findall("visual")) + list(link.findall("collision")):
                mesh = element.find("geometry/mesh")
                if mesh is not None and mesh.get("filename"):
                    rel = mesh.get("filename")
                    check((path.parent / rel).is_file(), f"Missing mesh: {rel}")
                    dae_found.add(pathlib.Path(rel).name)
                    if (path.parent / rel).is_file() and (path.parent / rel).stat().st_size < 200:
                        check(False, f"Suspiciously small mesh (Git LFS pointer?): {rel}")
                    if element.tag == "visual":
                        tex = element.find("material/texture")
                        if tex is not None and tex.get("filename"):
                            tex_rel = tex.get("filename")
                            check((path.parent / tex_rel).is_file(), f"Missing texture: {tex_rel}")
                            textures_found[pathlib.Path(rel).name] = tex_rel
        for dae in required:
            check(dae in dae_found, f"Missing visual DAE reference: {dae}")
            check(dae in textures_found, f"Missing explicit visual texture for {dae}")
    print(f"Package: {root}")
    if errors:
        for item in errors:
            print(f"FAIL: {item}")
        return 1
    print("PASS: 24-DoF URDF, all referenced meshes, 3 textured DAEs, manifest and saved JSON configs")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
