# AGENTS.md — Miavent

App de descubrimiento de **eventos gratuitos** en Miami. Proyecto personal de Jorge (desarrollo
Android/Flutter en Miami), hoy **portfolio y utilidad propia**; si algún día hay tráfico y
suscriptores, se decide si se monetiza. Este fichero es el contrato de trabajo: si algo de aquí
choca con una idea tuya, manda este fichero.

## Lee esto antes de tocar código

1. `docs/arranque-mvp.md` — plan de ejecución por fases, con criterios de aceptación y horas.
2. `docs/fuentes-eventos.md` — catálogo de fuentes con estado de verificación, cuotas y reglas.
3. `docs/ingesta-eventos.md` — contrato de datos, arquitectura y riesgos legales.
4. `docs/pipeline-desarrollo.md` — procedimiento de trabajo (spec → gates → PR → merge).
5. `specs/*.toml` — encargos listos para el factory (ingesta FIU, suscripción).

## El pipeline que sigues, paso a paso

`docs/pipeline-desarrollo.md` es el procedimiento obligatorio: intake → spec → rama → implementa →
self-check (`flutter analyze`, `flutter test`, `dart format`) → gates → review → PR → merge → log.
Una fase = un spec = una rama = un PR. No abras una fase sin cerrar la anterior.

## Estado actual (no lo reescribas)

- Clean Architecture por features. `domain/` sin Flutter. 2.883 líneas Dart, 16 ficheros.
- Motor de deduplicación determinista en `domain/services/deduplication_engine.dart`, testeado.
- UI completa con 5 estados y tema *Midnight Miami*. No hace falta rediseñar nada.
- **Los datos son 7 eventos mock.** Todo lo demás ya está.

## Reglas del proyecto

- **Solo eventos gratuitos** (`is_free == true`). Si un evento no declara precio, no se asume gratis.
- **Nada de scraping de Eventbrite ni Luma.** Sus términos lo prohíben y su HTML cambia cada mes.
  Fuentes permitidas: FIU/Localist, biblioteca de Miami-Dade, calendarios ICS municipales,
  Ticketmaster Discovery y SeatGeek (con clave, desde el backend, nunca desde la app).
- **Las claves de API viven en el backend.** Nunca en el cliente ni en el repo.
- **Fechas en UTC** (`start_utc`) y `timezone: America/New_York`. Nada de `DateTime` local suelto.
- **Una instancia, un documento**: `id = "<source>:<event_id>:<instance_id>"`. Los eventos
  recurrentes tienen varias `event_instances` y cada una es una entrada distinta.
- **`geo` puede venir nulo.** Si falta: tabla de sedes conocidas por `location_name`; si tampoco,
  se guarda con `geo_missing: true` (se lista, no entra en el filtro de distancia).
- **Sin cuentas de usuario, sin anuncios, sin dashboard.** No los construyas aunque parezcan
  fáciles: están fuera de alcance a propósito.

## Orden de trabajo

Marca cada casilla solo cuando su criterio de aceptación esté cumplido y verificado.

- [ ] **Fase 0 — Firebase** (3 h): proyecto, Firestore, reglas. `events` y `sources` lectura
      pública y escritura denegada; `subscribers` todo denegado al cliente. Aceptación: un `get`
      anónimo a `events` funciona y a `subscribers` no.
- [ ] **Fase 1 — Ingesta FIU** (8 h): función programada cada 6 h que pagina
      `/api/2/events?days=120&pp=100`, filtra `free == true`, expande `event_instances` y hace
      upsert con `last_seen`. Aceptación: ≥ 100 eventos gratis reales, cero duplicados, y log con
      `encontrados / gratis / insertados / actualizados`.
- [ ] **Fase 2 — App contra Firestore** (5 h): `EventsRemoteDataSource` sustituye el mock, con
      caché en disco. Aceptación: la app pinta eventos reales y sin red sigue mostrando la caché.
- [ ] **Fase 3 — Suscripción** (6 h): formulario de un campo, función `subscribe` con doble opt-in
      y Buttondown/MailerLite. Estados: idle, enviando, éxito, ya suscrito, error. Aceptación:
      alta verificada de punta a punta, repetido no duplica, inválido no rompe la UI.
- [ ] **Fase 4 — Despliegue** (4 h): web público, dominio, página de privacidad, analítica.
      Aceptación: URL pública y un suscriptor real.
- [ ] **Fase 5 — Boletín semanal** (4 h, después): 10 eventos y baja en un clic funcionando.

Una fase no se abre sin cerrar la anterior. Un commit por fase, con el criterio de aceptación
escrito en el mensaje.

## Definición de "terminado"

- `flutter analyze` sin errores ni advertencias.
- `flutter test` verde, y **todo test que toque red tiene su fixture**: los tests corren offline.
- La funcionalidad se ha ejecutado de verdad (no vale "debería funcionar").
- Si algo no se pudo verificar, se dice explícitamente en el commit.

## Convenciones de código

- Nombres en inglés; textos de UI en inglés y español (el público es Miami).
- Un fichero, una responsabilidad. Si un widget pasa de 250 líneas, se parte.
- Sin dependencias nuevas sin justificar en el commit. Nunca paquetes con publisher no verificado.
- Nada de `print()`: logs con `dart:developer` o el logger del proyecto.

## Lo que no se hace nunca

- Tocar `main` directamente: rama por fase.
- Cambiar el tema, los colores o la tipografía sin que Jorge lo pida.
- Añadir eventos a mano en Firestore sin `source_id`: rompe la deduplicación y el `last_seen`.
- Inventar cifras de tráfico, suscriptores o eventos en la documentación.
