# Ingesta de eventos reales — plan de trabajo

Documento para el agente que continúe el desarrollo. Verificado el 2026-11-25 contra el código
del repo (`lib/` = 2.883 líneas Dart) y contra las fuentes, una por una, con peticiones reales.

## 1. Dónde está el proyecto hoy

| cosa | estado |
|---|---|
| Arquitectura | Clean Architecture por features, domain sin Flutter. Correcta. |
| Motor de deduplicación | Determinista, con umbrales 0.80 / 0.70 y ventana ±2 h. Testeado. |
| UI | 5 estados obligatorios, tema Midnight Miami. 1.400 líneas de widgets. |
| Datos | **7 eventos mock** en `mock_events_datasource.dart`. Nada real. |
| `material_ui` | Paquete **oficial** (`publisher: flutter.dev`, 4M descargas/mes). No es un typo ni un squat. |
| Backend | **No existe.** Y sin él no hay ingesta: el navegador no puede leer otros dominios (CORS). |

Conclusión: el producto no falla por la app, falla porque no tiene datos. Todo lo demás es
consecuencia.

## 2. Las fuentes, verificadas (esto es lo que decide el producto)

| fuente | tipo | auth | ¿gratis? | cobertura | veredicto |
|---|---|---|---|---|---|
| **FIU `calendar.fiu.edu/api/2/events`** (Localist) | REST JSON | ninguna | sí | eventos de FIU y socios, muchos gratuitos | ✅ **empezar aquí**. Probado hoy: HTTP 200, JSON con `events[]`, `first_date`, `venue` |
| **Localist** (otras universidades: UM, MDC si migran) | REST JSON | ninguna | sí | por institución | ✅ misma implementación, otro dominio |
| **Biblioteca de Miami-Dade (`mdpls.org`)** | HTML + `/rss/events` | ninguna | sí | 50+ sucursales, talleres gratuitos | ⚠ el endpoint JSON existe pero devuelve vacío sin parámetros de búsqueda; hay que usar la URL con filtros o parsear el HTML |
| **Ticketmaster Discovery API** | REST JSON | API key gratis | sí | 5.000 llamadas/día; catálogo **de pago** mayoritariamente | ⚠ sirve para "qué hay", no para "qué es gratis" |
| **SeatGeek Platform API** | REST JSON | API key | sí (con condiciones) | eventos con entradas | ⚠ igual: ticketing, no comunidad |
| **Eventbrite API** | REST | OAuth2 | — | **la búsqueda pública está retirada desde dic-2019** | ❌ no hay endpoint de descubrimiento. Solo funciona con tu propia organización |
| **Meetup API** | GraphQL | OAuth | **solo Meetup Pro** | grupos de pago | ❌ el REST antiguo está retirado; sin suscripción no hay acceso |
| **Luma** | sin API pública | — | — | — | ❌ solo scraping de endpoints internos: frágil y contra sus términos |
| **Miami Beach `events.miamibeachfl.gov`** (WordPress + The Events Calendar) | **REST JSON** + ICS | ninguna | sí | **1.141 eventos**, 229 páginas | ✅ **segunda fuente**. Probado hoy: `HTTP 200`, `total: 1141`, `date_utc`, `timezone`, `cost`, `venue`, `categories`. ICS en `?ical=1` como respaldo |
| Otros municipios (Coral Gables, Doral, Hialeah, Pinecrest) | HTML | ninguna | sí | variable | ⚠ probados sus `/wp-json/tribe/…`: 404/403. Usan otras plataformas; cada uno es un adaptador nuevo |
| **PredictHQ** | REST | clave | **de pago** | agregado global | ❌ para más adelante, si hay ingresos |

**La lectura estratégica**: los eventos comunitarios y gratuitos —que es tu diferencial— **no
están en las plataformas de ticketing**. Están en calendarios institucionales: universidades,
bibliotecas, parques, centros comunitarios, iglesias. Esas fuentes son JSON/ICS abiertos, sin
anti-bot y sin letra pequeña. Eventbrite y Luma son justo las que no puedes usar legalmente y
las que menos te aportan.

**Orden definitivo de integración** (corregido el 2026-11-25 tras probar las fuentes):
1. FIU / Localist — `free` explícito, sin auth.
2. Miami Beach — 1.141 eventos municipales, sin auth, con categorías.
3. Biblioteca de Miami-Dade — tras resolver sus parámetros.
4. Ticketmaster — solo para eventos con entrada; no como fuente principal.

**Aviso medido**: las coordenadas son el punto flojo de estas fuentes. En una muestra de 20
eventos de Miami Beach, solo **4 traían lat/lng**; en FIU muchos vienen con `geo` vacío. Hay que
geocodificar la dirección o mantener una tabla de sedes conocidas. Sin coordenadas no hay filtro
por distancia, que es tu diferencial.

## 3. Arquitectura que hay que construir

```
[fuentes]  FIU/Localist · MDPLS · Ticketmaster · ICS municipales
              │  fetch (cron cada 6 h)
              ▼
        [ingesta]  normalizar -> Event canónico
              │  dedupe en servidor (misma lógica que el motor Dart)
              ▼
        [almacén]  SQLite / Firestore: events, sources, runs
              │  API pública de solo lectura (JSON cacheado 5 min)
              ▼
        [app Flutter]  EventsRemoteDataSource -> reemplaza el mock
```

Tres decisiones que no se pueden posponer:

1. **Backend sí o sí.** Un cron en Cloud Run Jobs o una Cloud Function programada. Coste real:
   0-3 $/mes con este volumen. Sin backend no hay ingesta posible en Flutter Web.
2. **Identidad de evento**: `source + source_id` es la clave. Un evento sin eso no entra.
3. **Zona horaria**: normalizar a `America/New_York` **en la ingesta**, no en la vista.

## 4. Contrato de datos canónico

```json
{
  "id": "fiu:52516386834319",
  "source": "fiu_localist",
  "source_id": "52516386834319",
  "title": "Spring: Official registration ...",
  "title_normalized": "spring official registration",
  "description": "…",
  "start_utc": "2026-11-03T13:00:00Z",
  "end_utc": "2026-11-03T15:00:00Z",
  "timezone": "America/New_York",
  "is_free": true,
  "price_min": null,
  "venue": {"name": "FIU MM Campus", "address": "11200 SW 8th St",
            "lat": 25.7571, "lng": -80.3741, "geohash7": "dhww3j2"},
  "category": "academic",
  "url": "https://calendar.fiu.edu/event/...",
  "image_url": "…",
  "first_seen": "2026-11-25T08:00:00Z",
  "last_seen":  "2026-11-25T08:00:00Z",
  "status": "active"
}
```

Reglas: `id` estable, `last_seen` se actualiza en cada pasada, `status` pasa a `gone` cuando la
fuente deja de devolverlo dos pasadas seguidas (no se borra: se marca).

## 5. El pipeline, en fases con criterio de aceptación

**Fase 0 — Backend mínimo (6 h)**
Servicio con `/events?lat&lng&radius&free`, base SQLite y tabla `sources`. Aceptación: devuelve
los 7 eventos mock servidos desde la base, con los mismos campos que hoy.

**Fase 1 — Primera fuente real: FIU/Localist (8 h)**
Adaptador `LocalistSource` que pagina `/api/2/events?days=90&pp=100`. Aceptación: ≥ 100 eventos
reales insertados, `start_utc` correcto, cero duplicados por `source_id`, y un test que corre sin
red con una respuesta grabada (fixture).

**Fase 2 — Biblioteca de Miami-Dade (8 h)**
Resolver primero si `/rss/events` acepta parámetros (`?term=&r=&page=`) y devuelve JSON; si no,
parsear las páginas de resultados con un selector estable y un fixture. Aceptación: ≥ 50 eventos
de ≥ 5 sucursales, todos con `venue` y `is_free` correctos.

**Fase 3 — Deduplicación en servidor (6 h)**
Portar `DeduplicationEngine` a la ingesta, con dos correcciones:
- comparar **día exacto** antes de la ventana ±2 h (los eventos recurrentes se estaban fusionando);
- no fusionar si `source_id` difiere y la duración difiere más del 50 %.
Aceptación: 2 fuentes con el mismo evento real → 1 registro con `alternate_sources[]`; y un test
que demuestra que dos ediciones semanales del mismo mercado **no** se fusionan.

**Fase 4 — App contra la API (6 h)**
`EventsRemoteDataSource` con `http`, caché en disco y el mock detrás de un flag
(`--dart-define=USE_MOCK=true`). Aceptación: la app arranca contra la API real y sin red sigue
mostrando los últimos eventos.

**Fase 5 — Segunda ciudad (4 h)**
El código no debe tener "Miami" escrito dentro: `market = {name, bbox, timezone}` en config.
Aceptación: añadir Orlando es un fichero de configuración, no un cambio de código.

**Fase 6 — Operación (4 h)**
Cron cada 6 h, alerta si una fuente devuelve 0 eventos dos veces seguidas, y un panel de 10
líneas que diga cuántos eventos por fuente y cuántos caducados.

Total: **~42 h** hasta datos reales en producción.

## 6. Riesgos

- **Legal**: scraping de Eventbrite/Luma choca con sus términos. Con las fuentes de la tabla no
  hay problema, pero conviene revisar los términos de cada una antes de revender o mostrar ads.
- **Fragilidad**: cada fuente se rompe cuando cambian su web. Por eso cada adaptador necesita un
  fixture y un test que falle cuando el HTML/JSON cambie de forma.
- **Curación**: la calidad la da el trabajo semanal de revisar categorías y caducados, no el
  algoritmo. Con 40 eventos hay que revisarlos a mano; a partir de 200, no se puede.
- **Monetización**: eventos gratis = cero ingreso por transacción. Solo patrocinio o boletín.
  Antes de invertir 42 h, decide si esto es portfolio o negocio.

## 7. Lo que NO se hace

- Scraping de Eventbrite o Luma. Ni una línea: es el camino que se rompe y el que puede costar caro.
- Llamar APIs desde la app. La clave de Ticketmaster/SeatGeek nunca va en el cliente.
- Guardar la hora local sin zona. `DateTime` sin `timezone` es un bug esperando.
- Añadir eventos "a mano" sin `source_id`: rompe la deduplicación y el `last_seen`.

## 8. Orden para el agente

1. Leer este documento entero antes de tocar código.
2. Fase 0 → commit → tests verdes.
3. Fase 1 → commit → fixture + test sin red.
4. Fase 2, 3, 4, 5, 6 en ese orden. No abrir una fase sin cerrar la anterior.
5. Cada fase: `flutter analyze` limpio, `flutter test` verde y el criterio de aceptación escrito
   en el mensaje del commit.
