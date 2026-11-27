Write-Host "=== VERIFICACION DE DESPLIEGUE WEB (RELEASE BUILD) ==="
flutter build web --release
if ($LASTEXITCODE -ne 0) {
    Write-Error "Fallo la compilacion de produccion para Web"
    exit $LASTEXITCODE
}

$buildDir = "build/web"
$requiredFiles = @("index.html", "flutter_bootstrap.js", "manifest.json")

foreach ($file in $requiredFiles) {
    $filePath = Join-Path $buildDir $file
    if (-not (Test-Path $filePath)) {
        Write-Error "Fichero de artefacto web requerido no encontrado: $filePath"
        exit 1
    }
}

Write-Host "`n[OK] Artefactos estaticos para Web generados correctamente en $buildDir"
