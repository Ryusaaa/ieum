$ErrorActionPreference = "Stop"

python -m ruff check source_assets
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

python -m pytest -q
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Push-Location app
try {
    dart format --output=none --set-exit-if-changed lib test
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    flutter analyze --no-fatal-infos
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    flutter test
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}
