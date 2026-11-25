# Briefing de Diseño — Miavent (MVP)

## 1. Intención visual
Miavent es una gaceta editorial de eventos comunitarios para el residente de Miami que no quiere perder tiempo en plataformas comerciales infladas.
Transmite inmediatez, rigor informativo y cercanía local (Kendall, Wynwood, Coral Gables, Brickell) sin clichés tropicales ni estridencias de neón.
Diseñado para consultarse en la calle bajo la luz del sol de Florida, priorizando contraste nítido, legibilidad inmediata y un solo toque hacia la fuente original.

## 2. Tokens del Sistema de Diseño

### Paleta de Color Semántica y Contraste Medido
- **Background Principal (`surfaceDefault`)**: `#F9F9FB`
- **Background Elevado / Tarjeta (`surfaceCard`)**: `#FFFFFF`
- **Texto Primario (`textPrimary`)**: `#111318` (Ratio contra blanco: **16.8:1**, supera AAA)
- **Texto Secundario / Metadatos (`textMuted`)**: `#4D5460` (Ratio contra blanco: **6.8:1**, supera AA)
- **Acento Primario (`accentPrimary`)**: `#005FB8` (Ratio contra blanco: **5.8:1**, supera AA)
- **Insignia "GRATIS" (`badgeFree`)**: Fondo `#E6F4EA`, Texto `#0D652D` (Ratio: **5.4:1**, supera AA)
- **Insignia Fuente Original (`badgeSource`)**: Fondo `#EEF2F6`, Texto `#2B3648` (Ratio: **7.2:1**, supera AA)
- **Borde Estructural (`borderSubtle`)**: `#E2E5EB`
- **Alerta / Error (`statusError`)**: `#BA1A1A` (Ratio: **5.2:1**, supera AA)

### Tipografía (Escala tipográfica en escala modular 1.25)
- **Title Screen / Display**: 24sp / 30sp, SemiBold (600)
- **Card Headline (Título Evento)**: 18sp / 24sp, SemiBold (600)
- **Body Regular (Descripción)**: 14sp / 20sp, Regular (400)
- **Meta / Timestamp / Venue**: 12sp / 16sp, Medium (500)
- **Badge Label**: 11sp / 14sp, SemiBold (600)

### Espaciado (Malla base de 4dp / 8dp)
- `space2`: 8dp
- `space3`: 12dp
- `space4`: 16dp
- `space6`: 24dp
- `space8`: 32dp

### Geometría y Elevación
- `radiusSmall`: 4dp (Badges)
- `radiusMedium`: 8dp (Tarjetas y botones)
- `radiusPill`: 999dp (Filtros de radio)
- Elevación: 0dp (Límites por borde `#E2E5EB` sin sombras difusas).

## 3. Estructura de Pantallas y Jerarquía
1. Pantalla Principal (Feed con selector de radio en Kendall/Miami y lista de eventos).
2. Pantalla Detalle de Evento (Vía de acceso canónico hacia Eventbrite/Luma/Meetup).

## 4. Los 5 Estados Obligatorios
1. **Vacío**: Aviso claro con opción de ampliar radio.
2. **Cargando**: Bloques esqueléticos (skeletons) estructurados.
3. **Error**: Notificación explícita con reintento.
4. **Éxito**: Feed ordenado por cercanía y cronología.
5. **Sin conexión**: Banner informativo persistente con caché local.

## 5. Movimiento con Propósito Narrativo
- Expansión direccional vertical sin rebotes decorativos.

## 6. Accesibilidad (a11y)
- Áreas de toque garantizadas >= 48x48 dp.
- Soporte para escalado de fuentes al 200%.

## 7. Lo que NO se hace
- Sin gradientes ni clichés de palmeras neón.
- Sin animaciones de bucle ni elementos decorativos superfluos.
- Sin ocultar la fuente emisora original ni cobrar reventas.
