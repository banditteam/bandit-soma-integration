"""Launch NVIDIA SOMA viewer without Windows PowerShell `python -c` quoting.

This runs upstream code unchanged and only applies the GPU fallback we
validated on the NVIDIA GTX 1060 (sm_61).
"""

from __future__ import annotations

import argparse
import runpy
import sys
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description="Launch SOMA with Bandit-tested GPU settings")
    parser.add_argument("--mode", choices=("Converter", "Configurator"), default="Converter")
    args = parser.parse_args()

    soma_root = Path.cwd()
    if args.mode == "Converter":
        script = Path("app/bvh_to_csv_converter.py")
        argv = [str(script), "--config", "assets/default_bvh_to_csv_converter_config.json", "--viewer", "gl"]
    else:
        script = Path("app/tools/robot_config_generator.py")
        argv = [str(script), "--viewer", "gl"]

    if not script.is_file():
        parser.error(f"SOMA entry point not found: {soma_root / script}")

    import warp as wp

    # Older GPUs can fail in libmathdx/cuBLASDx tiled kernel compilation.
    # Disable MathDx accelerated paths, letting Warp use its fallbacks.
    wp.config.enable_mathdx_gemm = False
    wp.config.enable_mathdx_solver = False

    print(f"[Bandit SOMA] Launching {args.mode.lower()} from {soma_root}", flush=True)
    sys.argv = argv
    runpy.run_path(str(script), run_name="__main__")


if __name__ == "__main__":
    main()
