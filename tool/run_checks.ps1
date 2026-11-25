$ErrorActionPreference = "Stop"
$appData = Join-Path $PSScriptRoot "..\.temp_appdata"
$env:APPDATA = $appData
$env:LOCALAPPDATA = $appData

Set-Location (Join-Path $PSScriptRoot "..")
& "D:\Jorgito\flutter\SDk\flutter\bin\cache\dart-sdk\bin\dart.exe" run test/run_all_tests.dart
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
