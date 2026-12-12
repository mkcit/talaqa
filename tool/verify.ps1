# Full verification for Talaqa (run from the project root in PowerShell):
#   powershell -ExecutionPolicy Bypass -File tool\verify.ps1
# Add -Device windows (or a phone id from "flutter devices") to also run the on-device test.
param([string]$Device = "")

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot

function Step([string]$title, [scriptblock]$block) {
    Write-Host ""
    Write-Host "== $title ==" -ForegroundColor Cyan
    & $block
    if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: $title" -ForegroundColor Red; exit 1 }
}

Push-Location "$root\packages\assessment_engine"
Step "Assessment engine: packages" { dart pub get }
Step "Assessment engine: analyze" { dart analyze }
Step "Assessment engine: tests with coverage" { dart run coverage:test_with_coverage }
Step "Assessment engine: coverage >= 90%" { dart run tool/coverage_summary.dart coverage/lcov.info 90 }
Pop-Location

Push-Location "$root\packages\curriculum"
Step "Curriculum: packages" { dart pub get }
Step "Curriculum: analyze" { dart analyze }
Step "Curriculum: tests" { dart test }
Pop-Location

Push-Location "$root\packages\session_engine"
Step "Session engine: packages" { dart pub get }
Step "Session engine: analyze" { dart analyze }
Step "Session engine: tests with coverage" { dart run coverage:test_with_coverage }
Step "Session engine: coverage >= 90%" { dart run ../assessment_engine/tool/coverage_summary.dart coverage/lcov.info 90 }
Pop-Location

Push-Location "$root\packages\memory_engine"
Step "Memory engine: packages" { dart pub get }
Step "Memory engine: analyze" { dart analyze }
Step "Memory engine: tests with coverage" { dart run coverage:test_with_coverage }
Step "Memory engine: coverage >= 90%" { dart run ../assessment_engine/tool/coverage_summary.dart coverage/lcov.info 90 }
Pop-Location

Push-Location $root
Step "App: packages" { flutter pub get }
Step "App: analyze" { flutter analyze }
Step "App: tests" { flutter test }
if ($Device -ne "") {
    Step "App: on-device test ($Device)" { flutter test integration_test -d $Device }
}
Pop-Location

Write-Host ""
Write-Host "All checks passed." -ForegroundColor Green
