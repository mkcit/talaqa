# Builds the web version of Talaqa (runs in any browser, including iPhone Safari).
#   powershell -ExecutionPolicy Bypass -File tool\build_web.ps1
# Output: build\web  (host it on any static web host, e.g. GitHub Pages)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root

# All resources (CanvasKit, fonts) bundled locally: works offline and under strict hosts.
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: flutter build web" -ForegroundColor Red; exit 1 }

$web = Join-Path $root "build\web"
# Debug symbols are not needed to run the app.
Get-ChildItem $web -Recurse -Filter *.symbols | Remove-Item
# Relative base so the app works from any folder or sub-path.
$index = Join-Path $web "index.html"
(Get-Content $index -Raw -Encoding UTF8) -replace '<base href="/">', '<base href="./">' |
    Set-Content $index -Encoding UTF8 -NoNewline

Pop-Location
Write-Host "Web build ready in build\web" -ForegroundColor Green
