param(
    [string]$SomaPath = (Join-Path $env:USERPROFILE 'Desktop\soma-retargeter'),
    [ValidateSet('Converter', 'Configurator')]
    [string]$Mode = 'Converter'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    throw 'uv not found in PATH. Install uv and reopen PowerShell.'
}

$SomaPath = [System.IO.Path]::GetFullPath($SomaPath)
$entry = Join-Path $SomaPath 'app\bvh_to_csv_converter.py'
if (-not (Test-Path -LiteralPath $entry)) {
    throw "SOMA path invalid: $SomaPath"
}

# A real Python file avoids Windows PowerShell stripping quotes from python -c.
$runner = Join-Path $PSScriptRoot 'run_soma.py'
if (-not (Test-Path -LiteralPath $runner)) {
    throw "Missing launcher helper: $runner"
}

Push-Location -LiteralPath $SomaPath
try {
    & uv run python $runner --mode $Mode
    if ($LASTEXITCODE -ne 0) {
        throw "SOMA viewer exited with code $LASTEXITCODE"
    }
} finally {
    Pop-Location
}
