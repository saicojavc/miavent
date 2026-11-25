Write-Host "=== [1/2] CHECKS DETERMINISTAS EN DART ==="
dart run test/run_all_tests.dart
if ($LASTEXITCODE -ne 0) {
    Write-Error "Falló la suite de pruebas en Dart"
    exit $LASTEXITCODE
}

Write-Host "`n=== [2/2] CHECKS DEL BACKEND EN PYTHON ==="
python -m unittest discover -s backend/tests -p "test_*.py" -v
if ($LASTEXITCODE -ne 0) {
    Write-Error "Falló la suite de pruebas del backend en Python"
    exit $LASTEXITCODE
}

Write-Host "`n========================================================"
Write-Host "  TODOS LOS CHECKS DETERMINISTAS PASARON CON ÉXITO (0 FALLOS)"
Write-Host "========================================================"
