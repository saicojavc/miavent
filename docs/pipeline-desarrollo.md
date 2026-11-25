# Pipeline de desarrollo — Miavent

Procedimiento que sigue el agente para pasar de una fase a código integrado. No es una guía de
estilo: es el orden de operaciones con los gates que deciden. Si un gate no pasa, no se avanza.

```
intake ─► spec ─► [diseño] ─► rama ─► implementa ─► self-check ─► gates ─► review ─► PR ─► merge ─► log
                                          │                        │                    │
                                          └── falla: corrige ◄─────┘                    └─ falla: vuelve a implementa
```

## 0. Reglas de entrada

- Una fase del plan = **un spec = una rama = un PR**. Nunca dos fases en la misma rama.
- Se trabaja sobre `docs/ingesta-eventos` (o `main` cuando se integre), nunca en `main` directo.
- Antes de empezar: `git status` limpio. Si hay restos de una ejecución anterior, se archivan
  en `~/.hermes/archive/<fecha>/`, no se borran.

## 1. Intake

Entrada: la casilla de la fase en `AGENTS.md` y su criterio de aceptación en
`docs/arranque-mvp.md`.

Salida: una frase de alcance y la lista de ficheros que se van a tocar.

Regla dura: **si el alcance no cabe en `files_owned`, la fase está mal cortada**. Se parte en
dos fases, no se amplía la lista a mitad de camino.

## 2. Spec

Fichero: `specs/miavent-<fase>.toml`. Ya existen `miavent-ingesta-fiu.toml` y
`miavent-suscripcion.toml` como plantilla.

Orden obligatorio del TOML (si `intent` va después de `[checks]`, se convierte en clave de esa
tabla y `validate` falla):

```toml
id = "miavent-fase1-ingesta"
title = "…"
repo = "d:/Jorgito/Proyects/Miavent/miavent"
files_owned = ["lib/…", "test/…"]
intent = """…"""            # antes de [checks]
requirements = ["…"]
[checks]
commands = ["flutter analyze", "flutter test"]
```

Gate: `python bin\factory validate --plan` sin errores.

## 3. Diseño (solo si hay UI nueva)

Se salta en las fases 0, 1, 2 y 5. Se usa en la 3 (formulario) y en cualquier pantalla nueva:
`design = true` en el spec → `runs/<spec>/design.md` → el briefing entra en el prompt del
implementador. Las skills están en `skills/` del factory.

Gate: existe `runs/<spec>/design.md` y respeta el tema existente (Midnight Miami). No se
introduce un segundo sistema visual.

## 4. Rama

```powershell
git checkout docs/ingesta-eventos
git pull
git checkout -b feat/fase1-ingesta-fiu
```

Nombre: `feat/<fase>-<resumen>`, `fix/…` para correcciones, `docs/…` para documentación.

## 5. Implementación

Con el factory:

```powershell
python bin\factory doctor
python bin\factory run miavent-fase1-ingesta --no-merge
```

Con agente de IDE (Android Studio / Antigravity), `adapter = "manual"`:

```powershell
python bin\factory run miavent-fase1-ingesta --no-merge
# el encargo espera en runs\miavent-fase1-ingesta\manual\implement-prompt.md
# al terminar, escribir implement-done.json con {"ok": true}
```

Reglas durante la implementación:
- Solo se escriben los ficheros de `files_owned`. Un fichero extra = run fallido.
- Sin dependencias nuevas sin justificar. Cero paquetes con publisher no verificado.
- Tests que tocan red llevan **fixture grabado**; la suite corre offline.
- Fechas en UTC, `timezone: America/New_York`. Una instancia de evento = un documento.

## 6. Self-check (antes de los gates)

El agente ejecuta y pega la salida real, no la resume:

```powershell
flutter analyze
flutter test
dart format --set-exit-if-changed lib test
```

Gate: los tres en verde. Si `dart format` cambia algo, se commitea el formateo **antes** del
commit de la fase.

## 7. Gates deterministas

| gate | quién lo decide | qué mira |
|---|---|---|
| ownership | `lib/pipeline.py` | ficheros cambiados ⊆ `files_owned` |
| checks | el spec | `flutter analyze`, `flutter test` (código de salida) |
| boundaries | `lib/stack_android.py` (si aplica) | imports entre capas |
| review | departamento `review` | solo el diff: correctitud, seguridad, requisito incumplido |

Se leen en `runs/<spec>/result.json`: `stages.ownership.stray`, `stages.checks.results`,
`stages.review.blockers`.

Gate: `passed == true` y `stages.review.blockers == []`.

## 8. Review humano (Jorge)

Tres preguntas, y con eso basta:
1. ¿Hace lo que dice el criterio de aceptación, ejecutado de verdad?
2. ¿Rompe algo de lo que ya funcionaba?
3. ¿Mete algo fuera de alcance (cuentas, anuncios, dashboard, rediseño)?

Un "no" claro → vuelve a implementación. Un "sí, pero" → se abre una fase nueva, no se amplía la
actual.

## 9. Commit y PR

```powershell
git add -A
git commit -m "feat(fase1): ingesta FIU con event_instances y filtro free

Aceptación: 128 eventos gratis, 0 duplicados, start_utc en UTC.
Verificado: flutter analyze limpio, flutter test 24/24."
git push -u origin feat/fase1-ingesta-fiu
gh pr create --base docs/ingesta-eventos --fill
```

El mensaje **incluye el criterio de aceptación y la verificación**. Sin eso, el PR no se abre.

## 10. Merge

```powershell
python bin\factory run miavent-fase1-ingesta --merge   # solo si passed == true
```

O merge manual del PR si fue en modo `manual`. Después: borrar la rama, marcar la casilla en
`AGENTS.md`, y anotar en `docs/bitacora.md` una línea: fase, fecha, qué quedó fuera.

## 11. Despliegue (fases 4 y 5)

```powershell
flutter build web --release
firebase deploy --only hosting,functions,firestore:rules
```

Gate: URL pública responde 200, y una lectura anónima a `subscribers` sigue devolviendo permiso
denegado.

## 12. Cuándo se para todo

- Un gate falla dos veces por la misma causa → se para y se replantea el spec, no se insiste.
- Una fuente devuelve 0 eventos dos ejecuciones seguidas → se avisa; no se rellena con datos
  inventados ni con eventos manuales sin `source_id`.
- Cualquier tentación de scrapear Eventbrite o Luma → se descarta en el momento.

## Anexo: fases del MVP mapeadas al pipeline

| fase | spec | ¿diseño? | checks |
|---|---|---|---|
| 0 Firebase y reglas | `miavent-fase0-firebase.toml` | no | `firebase emulators:exec` o script de reglas + `flutter analyze` |
| 1 Ingesta FIU | `miavent-ingesta-fiu.toml` | no | `flutter analyze`, `flutter test` |
| 2 App contra Firestore | `miavent-fase2-remote.toml` | no | `flutter analyze`, `flutter test` |
| 3 Suscripción | `miavent-suscripcion.toml` | sí | `flutter analyze`, `flutter test` |
| 4 Despliegue | `miavent-fase4-deploy.toml` | no | build web + smoke HTTP |
| 5 Boletín | `miavent-fase5-boletin.toml` | no | envío de prueba con 10 eventos y una baja |
