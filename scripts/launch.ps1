param(
    [string]$SomaPath = (Join-Path $env:USERPROFILE 'Desktop\soma-retargeter'),
    [ValidateSet('Converter', 'Configurator')]
    [string]$Mode = 'Converter'
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command uv -ErrorAction SilentlyContinue)) { throw 'uv not found in PATH. Install uv, then open a fresh PowerShell.' }
if (-not (Test-Path (Join-Path $SomaPath 'app\bvh_to_csv_converter.py'))) { throw "SOMA path invalid: $SomaPath" }
$scriptFile = if ($Mode -eq 'Converter') { 'app/bvh_to_csv_converter.py' } else { 'app/tools/robot_config_generator.py' }
# The flags below fixed libmathdx/cuBLASDx tiled GEMM compilation on our GTX 1060 (sm_61).
$pythonCode = 'import runpy, sys, warp as wp; wp.config.enable_mathdx_gemm = False; wp.config.enable_mathdx_solver = False; script = sys.argv[1]; sys.argv = [script, "--viewer", "gl"] + (["--config", "assets/default_bvh_to_csv_converter_config.json"] if script.endswith("bvh_to_csv_converter.py") else []); runpy.run_path(script, run_name="__main__")'
Push-Location $SomaPath
try {
    & uv run python -c $pythonCode $scriptFile
    if ($LASTEXITCODE -ne 0) { throw "SOMA viewer exited with code $LASTEXITCODE" }
} finally {
    Pop-Location
}
