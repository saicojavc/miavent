# Arranque del MVP — eventos gratis + suscripción por correo

Objetivo de esta etapa: **una app con eventos reales y gratuitos de Miami, y un formulario de
correo dentro de la app**. Nada de anuncios, cuentas ni dashboard. Portfolio primero; si hay
tráfico y suscriptores, se decide después.

## 1. Decisiones tomadas (y por qué)

| decisión | elección | motivo |
|---|---|---|
| Backend | **Firebase** (Firestore + Cloud Functions + Scheduler) | ya lo usas en Mi-mercado y Amigo invisible; capa gratuita de sobra para este volumen; la app lee Firestore directo y te ahorra escribir una API |
| Fuente inicial | **FIU Localist** (`calendar.fiu.edu/api/2/events`) | JSON, sin auth, con campo `free` y `event_instances` |
| Filtro | **solo `free = true`** | es el diferencial y evita el problema de precios |
| Correo | **Buttondown o MailerLite** desde la función | doble opt-in, baja automática y envío del boletín sin programarlo tú |
| Alcance | Miami-Dade entero desde el principio | Kendall es el centro de gravedad, no el límite |

Coste esperado: **0 $/mes**. Firestore gratis hasta 50.000 lecturas/día; Cloud Functions, 2 M de
invocaciones; Scheduler, 3 trabajos gratis.

## 2. Lo que el calendario de FIU te da de verdad (verificado)

Campos útiles del JSON: `id`, `title`, `description_text`, `first_date`, `last_date`, `free`,
`ticket_cost`, `geo{latitude, longitude, street, city, zip}`, `location_name`, `event_instances[]
{start, end, all_day}`, `filters`, `tags`, `photo_url`, `localist_url`, `localist_ics_url`.

Dos trampas comprobadas en la muestra real:

1. **`geo` viene vacío en muchos eventos** (`latitude: null`). Sin coordenadas no hay filtro por
   radio. Solución: tabla de sedes conocidas (`location_name` → lat/lng) y, si no está, se guarda
   con `geo_missing: true` y se muestra en la lista pero no en el filtro de distancia.
2. **Un evento puede tener varias `event_instances`** (recurrente). La app debe pintar instancias,
   no eventos: mismo `id`, distinta fecha. Si se guarda solo `first_date` se pierden las ediciones
   semanales.

## 3. Esquema en Firestore

```
events/{id}                 id = "fiu:<localist_id>:<instance_id>"
  source, source_id, title, title_normalized, description
  start_utc (Timestamp), end_utc, timezone, all_day
  is_free, price_min, ticket_url
  venue {name, address, lat, lng, geohash7} | geo_missing
  category, tags[], image_url, url
  first_seen, last_seen, status ("active" | "gone")
  promoted: false            # reservado, no se usa todavía
  owner_id: null             # reservado para el futuro dashboard

sources/{source}            last_run, events_found, events_kept, error
subscribers/{hash(email)}   email, created_at, confirmed, source_app, consent_version
```

Reglas: `events` y `sources` → **lectura pública, escritura denegada**; `subscribers` →
**todo denegado al cliente** (solo la función escribe).

## 4. Ingesta (Cloud Function programada, cada 6 h)

```
Scheduler ─► ingest_fiu()
   1. GET /api/2/events?days=120&pp=100  (paginar hasta agotar)
   2. filtrar free == true
   3. por cada event_instances[i] → documento events/{id}
   4. geo: la del evento; si null, tabla de sedes; si no, geo_missing
   5. upsert con last_seen = now
   6. los que no aparecieron en 2 pasadas seguidas → status = "gone"
   7. escribir sources/fiu con contadores
```

Criterio de aceptación: ≥ 100 eventos gratis en Firestore, cero duplicados, `start_utc` en UTC y
`timezone: America/New_York`, y un log con `encontrados / gratis / insertados / actualizados`.

## 5. Suscripción dentro de la app

Pantalla: campo de correo + botón + una línea de texto legal. Sin cuenta, sin contraseña.

```
App ─► httpsCallable("subscribe") { email, app_version }
        ├─ valida formato y dominio desechable
        ├─ normaliza a minúsculas y hashea
        ├─ si ya existe y está confirmado → responde "ya estás dentro" (idempotente)
        ├─ crea subscribers/{hash} {confirmed: false}
        └─ llama a Buttondown/MailerLite → envía el correo de confirmación
```

Reglas de producto:
- **Doble opt-in obligatorio.** Nadie entra en la lista sin pulsar el enlace del correo.
- Un solo campo. Ni nombre, ni teléfono, ni intereses. Cada campo extra baja la conversión.
- La app no guarda el correo en local ni lo usa para nada más.
- Baja en un clic desde cualquier envío (lo pone la plataforma de correo).
- Página de privacidad enlazada desde el formulario: qué guardas, para qué, cómo se borra.

Criterio de aceptación: correo válido → aparece en `subscribers` como `confirmed: false` y llega
el correo de confirmación; correo repetido → no crea duplicado; correo inválido → error claro en
la UI, sin excepción.

## 6. Fases y horas

| fase | qué | horas | aceptación |
|---|---|---|---|
| 0 | Proyecto Firebase, Firestore, reglas, entornos | 3 | reglas desplegadas; un `get` anónimo a `events` funciona y a `subscribers` no |
| 1 | `ingest_fiu` + Scheduler | 8 | ≥ 100 eventos gratis reales en Firestore |
| 2 | `EventsRemoteDataSource` en la app | 5 | la app pinta eventos reales y sigue funcionando sin red con la caché |
| 3 | Formulario + `subscribe` + Buttondown | 6 | alta con doble opt-in verificada de punta a punta |
| 4 | Despliegue web, dominio, privacidad, analítica | 4 | URL pública + 1 suscriptor real tuyo |
| 5 | Boletín semanal automático | 4 | primer envío con 10 eventos y 1 baja funcionando |

**Total: ~30 horas.** Con las fases 0-4 (~26 h) ya tienes algo que enseñar y usar.

## 7. Orden de ejecución para el agente

1. Leer `docs/ingesta-eventos.md` (fuentes y contrato) y este documento.
2. Fase 0 → commit. Fase 1 → commit con el log de la corrida real pegado.
3. Fase 2 → commit con el datasource y su test con fixture.
4. Fase 3 → commit con la función y el test del validador (sin red).
5. `flutter analyze` limpio y `flutter test` verde en cada commit.

## 8. Lo que NO se construye ahora

- Cuentas de usuario, favoritos, notificaciones push.
- Anuncios. Con el tráfico de arranque no pagan ni el café, y complican la política de contenido.
- Dashboard para negocios: eso es otro producto y otras 150 horas.
- Scraping de Eventbrite o Luma: sus términos lo prohíben y su HTML cambia cada mes.

## 9. La única métrica que importa en esta etapa

**Suscriptores confirmados por semana.** No visitas, no descargas, no eventos en la base. Si en
tres meses hay 500 correos confirmados, el proyecto tiene algo que un patrocinador paga. Si hay
20, es una app bonita y ya está.
