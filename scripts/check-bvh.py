"""Optional structural check for a contributor's BVH against a SOMA reference.

This detects common hierarchy/channel mismatches. It is *not* a guarantee
that source poses, axes, units or motion quality are SOMA-compatible.
This utility only reads files and does not upload or modify any motion.
"""

from __future__ import annotations

import argparse
import re
from pathlib import Path


def read_hierarchy(path: Path):
    content = path.read_text(encoding="utf-8-sig", errors="replace")
    match = re.search(r"(?m)^\s*MOTION\s*$", content)
    if not match:
        raise ValueError(f"Missing MOTION section in {path}")
    tokens = re.findall(r"\{|\}|[^\s{}]+", content[: match.start()])
    nodes = []
    stack = []
    pending = None
    i = 0
    while i < len(tokens):
        tok = tokens[i]
        if tok in ("ROOT", "JOINT"):
            if i + 1 >= len(tokens):
                raise ValueError("Missing name after ROOT or JOINT")
            pending = (tok, tokens[i + 1])
            i += 2
            continue
        if tok == "End":
            pending = ("End", "Site")
            i += 2  # Skip 'Site'
            continue
        if tok == "{":
            if pending is None:
                raise ValueError("Unexpected '{' in BVH hierarchy")
            kind, name = pending
            path_name = "/".join([entry["name"] for entry in stack] + [name])
            node = {"name": name, "path": path_name, "kind": kind, "channels": ()}
            stack.append(node)
            if kind != "End":
                nodes.append(node)
            pending = None
        elif tok == "}":
            if not stack:
                raise ValueError("Unexpected '}' in BVH hierarchy")
            stack.pop()
        elif tok == "OFFSET":
            i += 3
        elif tok == "CHANNELS":
            count = int(tokens[i + 1])
            if not stack:
                raise ValueError("CHANNELS without bone")
            stack[-1]["channels"] = tuple(tokens[i + 2 : i + 2 + count])
            i += 1 + count
        i += 1
    if not nodes or stack:
        raise ValueError("Incomplete BVH hierarchy")
    return [(n["path"], n["channels"]) for n in nodes]


def main():
    parser = argparse.ArgumentParser(description="Check likely SOMA BVH hierarchy compatibility")
    parser.add_argument("candidate", type=Path, help="Your own BVH")
    parser.add_argument("reference", type=Path, help="An upstream SOMA-compatible BVH")
    args = parser.parse_args()

    candidate = read_hierarchy(args.candidate)
    reference = read_hierarchy(args.reference)
    if candidate == reference:
        print(f"LIKELY STRUCTURALLY COMPATIBLE: {len(candidate)} named joints and channel layouts match.")
        print("This does NOT check axis conventions, bone offsets, poses, scale or motion quality.")
        return

    print("SKELETON MISMATCH: source is not structurally identical to the SOMA reference.")
    print(f"Candidate joints: {len(candidate)}; reference joints: {len(reference)}")
    candidates = dict(candidate)
    refs = dict(reference)
    missing = sorted(refs.keys() - candidates.keys())
    extra = sorted(candidates.keys() - refs.keys())
    altered = [p for p in refs.keys() & candidates.keys() if refs[p] != candidates[p]]
    for label, items in (("Missing SOMA bone paths", missing), ("Extra bone paths", extra), ("Different rotation/position channels", altered)):
        if items:
            print(f"{label} ({len(items)}):")
            for name in items[:12]:
                print(f"  - {name}")
            if len(items) > 12:
                print(f"  ... and {len(items) - 12} more")
    print("A skeleton retarget/conversion step is likely required. Renaming the BVH file is not sufficient.")
    raise SystemExit(2)


if __name__ == "__main__":
    main()
