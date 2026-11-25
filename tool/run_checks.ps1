$ErrorActionPreference = "Stop"
$appData = Join-Path $PSScriptRoot "..\.temp_appdata"
$env:APPDATA = $appData
$env:LOCALAPPDATA = $appData

Set-Location (Join-Path $PSScriptRoot "..")

Write-Host "=== [1/2] CHECKS DETERMINISTAS EN DART ==="
& "D:\Jorgito\flutter\SDk\flutter\bin\cache\dart-sdk\bin\dart.exe" run test/run_all_tests.dart
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "`n=== [2/2] CHECKS DEL BACKEND EN PYTHON ==="
& "C:\Users\arian\AppData\Local\Python\bin\python.exe" -m unittest discover -s "backend/tests" -p "test_*.py" -v
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
