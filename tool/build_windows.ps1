# يبني تطبيق ويندوز ثم ملف التثبيت بأمر واحد.
# التشغيل من جذر المشروع في PowerShell:   .\tool\build_windows.ps1
# يحتاج: Flutter، وVisual Studio مع "Desktop development with C++".
# اختياري: Inno Setup 6 لصنع ملف التثبيت (بدونه تحصل على مجلد التطبيق فقط).
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

Write-Host '1) فحص الأدوات...' -ForegroundColor Cyan
flutter doctor -v | Select-String -Pattern 'Visual Studio|Windows Version' | ForEach-Object { $_.Line }

Write-Host '2) تنزيل الحزم...' -ForegroundColor Cyan
flutter pub get

Write-Host '3) بناء التطبيق (أول مرة تأخذ بضع دقائق)...' -ForegroundColor Cyan
flutter build windows --release
$app = 'build\windows\x64\runner\Release'
Write-Host "   التطبيق جاهز: $app\talaqa.exe" -ForegroundColor Green

$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") |
  Where-Object { Test-Path $_ } | Select-Object -First 1
if ($iscc) {
  Write-Host '4) صنع ملف التثبيت...' -ForegroundColor Cyan
  & $iscc 'installer\windows\talaqa.iss' | Out-Null
  $setup = Get-ChildItem 'build\installer\*.exe' | Sort-Object LastWriteTime | Select-Object -Last 1
  Write-Host "   ملف التثبيت: $($setup.FullName)" -ForegroundColor Green
  explorer.exe /select,"$($setup.FullName)"
} else {
  Write-Host '4) Inno Setup غير مثبّت: شغّل التطبيق مباشرة من المجلد أعلاه، أو ثبّته من jrsoftware.org لصنع ملف تثبيت.' -ForegroundColor Yellow
  explorer.exe $app
}
