Write-Host "=== [1/3] CHECKS DETERMINISTAS EN FLUTTER ==="
flutter test test/run_all_tests.dart
if ($LASTEXITCODE -ne 0) {
    Write-Error "Fallo la suite de pruebas en Flutter"
    exit $LASTEXITCODE
}

Write-Host "`n=== [2/3] CHECKS DEL BACKEND EN PYTHON ==="
python -m unittest discover -s backend/tests -p "test_*.py" -v
if ($LASTEXITCODE -ne 0) {
    Write-Error "Fallo la suite de pruebas del backend en Python"
    exit $LASTEXITCODE
}

Write-Host "`n=== [3/3] VERIFICACION DE COMPILACION Y DESPLIEGUE WEB ==="
powershell -ExecutionPolicy Bypass -File tool/verify_web_build.ps1
if ($LASTEXITCODE -ne 0) {
    Write-Error "Fallo la verificacion del build para Web"
    exit $LASTEXITCODE
}

Write-Host "`n========================================================"
Write-Host "  TODOS LOS CHECKS DETERMINISTAS PASARON CON EXITO (0 FALLOS)"
Write-Host "========================================================"
