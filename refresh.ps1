# Refresh pool schedules, then commit and push docs/data if anything changed.
# Run from anywhere:  powershell -File refresh.ps1 [-Python C:\path\to\python.exe] [-NoPush]
# Must run on a machine whose IP the pool sites don't block (i.e. not GitHub Actions).
param(
    [string]$Python = $(if ($env:OCEANMAN_PYTHON) { $env:OCEANMAN_PYTHON } else { "python" }),
    [switch]$NoPush
)

Set-Location $PSScriptRoot

& $Python generate.py --refresh
$generateExit = $LASTEXITCODE   # 1 = some pool needs attention; data is still written

if (-not (git status --porcelain docs/data)) {
    Write-Host "No data changes."
    exit $generateExit
}

git add docs/data
git commit -m "chore: aktualizacja danych"
if (-not $NoPush) { git push }
exit $generateExit
