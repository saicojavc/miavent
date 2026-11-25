# Catálogo de fuentes de eventos

Verificado el **2026-11-25** con peticiones reales desde este equipo. La app apunta a todo tipo de
eventos; hoy se implementan solo los gratuitos, pero el catálogo cubre ambos mundos.

**Leyenda**: ✅ probado hoy (HTTP 200 + contenido real inspeccionado) · 🟡 documentado, sin prueba
de datos · 💰 de pago · ⛔ descartado

---

## Nivel 1 — Institucionales (sin clave, sin cuota, sin letra pequeña)

### 1.1 FIU — Localist ✅
```
GET https://calendar.fiu.edu/api/2/events?days=120&pp=100
```
- **Auth**: ninguna. **Formato**: JSON. **Paginación**: `page=2,3…` hasta `page.total`.
- **Campos útiles**: `id`, `title`, `description_text`, `free` (booleano), `ticket_cost`,
  `first_date`, `last_date`, `event_instances[]{start,end,all_day}`, `location_name`,
  `geo{latitude,longitude,street,city,zip}`, `filters`, `tags`, `photo_url`, `localist_url`.
- **Filtro de gratis**: directo con `free == true`. No hay que adivinar por precio.
- **Trampas medidas**: `geo` vacío en buena parte de los eventos; varias `event_instances` por
  evento (una entrada por instancia, no por evento).
- **Ventaja**: cualquier universidad con Localist usa el mismo formato → un adaptador, N ciudades.
- **Esfuerzo de integración**: ~6 h. **Riesgo**: bajo.

### 1.2 Miami Beach — The Events Calendar (WordPress) ✅
```
GET https://events.miamibeachfl.gov/wp-json/tribe/events/v1/events?per_page=100&page=1
GET https://events.miamibeachfl.gov/events/?ical=1        (respaldo ICS)
```
- **Auth**: ninguna. **Formato**: JSON (o ICS). **Volumen probado**: `total: 1141`, `229` páginas.
- **Campos útiles**: `title`, `start_date`, `end_date`, `date_utc`, `timezone` (America/New_York),
  `cost`, `url`, `description`, `excerpt`, `categories[]`, `venue{venue,address,city,zip,geo_lat,geo_lng,phone}`.
- **Filtro de gratis**: `cost` vacío o `0`. Ojo: vacío ≠ gratis demostrado; se marca
  `is_free: true` solo si `cost` es vacío/0 **y** el título o la descripción no mencionan precio.
- **Trampa medida**: solo **4 de 20** eventos traían coordenadas. Hay que geocodificar la sede.
- **Escala**: el patrón `The Events Calendar` lo usan muchos municipios; probados Coral Gables,
  Doral, Hialeah y Pinecrest → 404/403, cada uno necesita su propio adaptador.
- **Esfuerzo**: ~6 h. **Riesgo**: bajo (mismo CMS que otros 50 municipios de EE. UU.).

### 1.3 Biblioteca de Miami-Dade (MDPLS) 🟡
```
GET https://mdpls.org/events                 (HTML con filtros)
GET https://mdpls.org/rss/events             (JSON: {"result":…, "data":[…]} — vacío sin parámetros)
```
- **Auth**: ninguna. **Formato**: HTML server-rendered + un endpoint JSON que hay que aprender a
  parametrizar (`term`, `r`, página).
- **Campos a extraer del HTML**: título, fecha, sucursal, categoría, enlace al evento.
- **Valor**: 50+ sucursales, talleres y actividades gratuitas todo el año. Es el corazón del
  "plan gratis de barrio".
- **Esfuerzo**: ~8 h (hay que descubrir la query del feed o parsear con fixture).
  **Riesgo**: medio (HTML puede cambiar).

### 1.4 Otras del nivel 1
| fuente | estado | nota |
|---|---|---|
| Condado de Miami-Dade (`miamidade.gov/global/calendar/global.page`) | 🟡 | Portal 200, pero los eventos se pintan con JS y no hay feed público. Requiere render headless o su API interna. Aparcar. |
| Miami-Dade Parks (`sites/global/calendar/parks.page`) | 🟡 | Igual: HTML+JS. Valor alto (eventos al aire libre gratis), coste alto. |
| City of Miami (`apps.miamigov.com/Calendar/`) | 🟡 | 200 HTML. Mayormente reuniones municipales; poco "plan de ocio". Fase tardía. |
| Miami & Miami Beach (GMCVB, `miamiandbeaches.com/events`) | 🟡 | 200 HTML, agenda turística. Sin API; consultar acuerdo de distribución antes de reutilizar. |
| Miami-Dade Cultural Affairs (`miamidadearts.com/calendar`) | 🟡 | 200 HTML. Arte y cultura; mismo problema de extracción. |

---

## Nivel 2 — APIs comerciales (clave gratuita, cuota)

### 2.1 Ticketmaster Discovery 🟡
```
GET https://app.ticketmaster.com/discovery/v2/events.json
    ?apikey=KEY&city=Miami&stateCode=FL&countryCode=US&size=100&page=0
```
- **Auth**: API key por registro. **Cuota documentada**: 5.000 consultas/día, 5 req/s.
- **Campos**: `name`, `dates.start.dateTime` + `timezone`, `priceRanges[]`, `classifications[]`,
  `_embedded.venues[].location{latitude,longitude}`, `url`, `images[]`.
- **Para qué sirve**: conciertos, teatro, deporte. **Para qué no**: eventos gratuitos de barrio;
  su catálogo es de ticketing y `priceRanges` suele venir con precio > 0.
- **Esfuerzo**: ~4 h. **Riesgo**: bajo.

### 2.2 SeatGeek Platform 🟡
```
GET https://api.seatgeek.com/2/events?client_id=KEY&venue.city=Miami&per_page=100
```
- **Auth**: `client_id`. **Formato**: JSON. **Campos**: `title`, `datetime_utc`, `venue{location{lat,lon}}`,
  `stats`, `taxonomies`, `url`.
- **Perfil**: igual que Ticketmaster — entradas, no comunidad. Útil como segunda fuente comercial.

### 2.3 FindLocal ✅ (documentación) / 🟡 (datos)
```
GET https://findlocal.community/api/events?city=miami          (Authorization: Bearer KEY)
GET https://findlocal.community/api/playground/events?city=miami   (sin clave, 5 filas)
```
- **Cobertura**: **91 metros** de EE. UU. y Reino Unido + 44 europeos; Miami incluido en su lista.
- **Plan gratuito** (leído en su propio `openapi.json`): **100 llamadas/mes**, parada dura,
  30 req/min, **máximo 100 filas por llamada**, atribución obligatoria. Orientado a evaluación.
- **Endpoints**: `/events`, `/events/{id}`, `/venues`.
- **Estado**: el playground devuelve **Cloudflare 403** a peticiones automáticas; no se pudo
  inspeccionar una respuesta real. No está caído, pero no está probado.
- **Veredicto**: interesante por su catálogo hiperlocal (conciertos pequeños, lecturas, clases),
  pero 100 llamadas/mes no sostienen una app. Sirve para evaluar, no para producción.

---

## Nivel 3 — De pago o inviables

| fuente | estado | por qué |
|---|---|---|
| PredictHQ | 💰 | Agregador global con API excelente (impacto, geo, categorías), pero de pago. Solo si algún día hay ingresos. |
| Eventbrite | ⛔ | La búsqueda pública de eventos se retiró el **12-dic-2019**. No hay endpoint de descubrimiento; solo funciona con tu propia organización. Cualquier tutorial que lo use está muerto. |
| Meetup | ⛔ | El REST antiguo está retirado; la GraphQL exige **Meetup Pro** de pago. |
| Luma | ⛔ | No tiene API pública. Solo endpoints internos: frágil y contra sus términos. |
| Facebook Events | ⛔ | Facebook cerró el acceso a eventos en la API en 2018. |

---

## Resumen para decidir

| fuente | auth | gratis | volumen probado | esfuerzo | prioridad |
|---|---|---|---|---|---|
| FIU / Localist | no | sí | cientos de eventos | 6 h | **1** |
| Miami Beach / Tribe | no | sí | **1.141** | 6 h | **2** |
| MDPLS (biblioteca) | no | sí | 50+ sucursales | 8 h | **3** |
| Ticketmaster | key | sí (cuota) | sin probar | 4 h | 4 |
| SeatGeek | key | sí (cuota) | sin probar | 4 h | 5 |
| FindLocal | key | 100/mes | sin probar | 4 h | 6 (evaluación) |
| Condado / Parks / GMCVB | no | sí | HTML+JS | 10 h c/u | aplazar |

## Reglas de convivencia (aplican a todas)

1. **Un User-Agent identificable** con URL del proyecto y correo de contacto.
2. **Máximo 1 petición por segundo** por dominio, aunque la cuota permita más.
3. **Caché de 6 h** en el backend: no se pide a la fuente lo que ya se tiene.
4. **Guardar siempre `source`, `source_id` y `source_url`**. Sin procedencia no hay deduplicación
   ni forma de corregir un dato.
5. **No republicar la descripción completa**: título, extracto corto y enlace al original. Es lo
   que mantiene el uso dentro de lo razonable y lo que exigen varias de estas fuentes.
6. **Atribución visible** cuando la fuente la exija (FindLocal la exige por contrato).
7. **Respetar `robots.txt`** y parar si una fuente devuelve 403/429 de forma persistente.

## Cómo se comprueba que una fuente sigue viva (los 6 tests)

Cada adaptador debe pasar estos seis, y el resultado se anota en este documento:

1. HTTP 200 en la llamada real.
2. Cuerpo JSON (o feed) válido, no una página de error.
3. Devuelve eventos **futuros** en la zona correcta.
4. Al menos un evento se contrasta con su página original.
5. La paginación devuelve páginas distintas.
6. Las condiciones de uso permiten el uso previsto.

```bash
# ejemplo: Miami Beach, los seis de golpe
curl -s -o mb.json -w "HTTP %{http_code}\n" \
  "https://events.miamibeachfl.gov/wp-json/tribe/events/v1/events?per_page=20"
python3 -c "import json;d=json.load(open('mb.json'));print('total',d['total'],'paginas',d['total_pages'])"
```

## Estado actual de la verificación

- **FIU**: los 6 tests ✅ (HTTP 200, JSON, eventos futuros, paginación, condiciones abiertas).
- **Miami Beach**: los 6 tests ✅ (1.141 eventos, 229 páginas, ICS de respaldo).
- **MDPLS**: test 1 ✅ (HTTP 200), tests 2-5 pendientes por la parametrización del feed.
- **Ticketmaster / SeatGeek / FindLocal**: tests 1-2 pendientes (hace falta clave; FindLocal
  además bloquea clientes automáticos con Cloudflare).
