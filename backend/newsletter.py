import html
import os
import urllib.parse
from datetime import datetime, timezone

from db import DB_PATH, query_events

UNSUBSCRIBE_BASE_URL = "https://miavent.miami/unsubscribe"

def generate_newsletter_digest(
    subscriber_email: str,
    preferred_zones: list[str] = None,
    limit: int = 10,
    db_path: str = DB_PATH,
) -> dict:
    """Genera el boletín semanal en texto y HTML con los top N eventos comunitarios gratis."""
    all_events = query_events(free_only=True, db_path=db_path)

    # Filtrado por zonas preferidas si se especifican
    selected = []
    if preferred_zones and len(preferred_zones) > 0:
        zones_lower = [z.lower() for z in preferred_zones]
        for ev in all_events:
            v_name = (ev.get("venue", {}).get("name") or "").lower()
            v_addr = (ev.get("venue", {}).get("address") or "").lower()
            e_title = (ev.get("title") or "").lower()
            e_cat = (ev.get("category") or "").lower()

            matches_zone = any(z in v_name or z in v_addr or z in e_title or z in e_cat for z in zones_lower)
            if matches_zone:
                selected.append(ev)

    # Si el filtro por zonas devuelve menos de 3 eventos, complementar con los mejores de Miami
    if len(selected) < 3:
        for ev in all_events:
            if ev not in selected:
                selected.append(ev)

    selected = selected[:limit]

    encoded_email = urllib.parse.quote(subscriber_email)
    unsub_url = f"{UNSUBSCRIBE_BASE_URL}?email={encoded_email}"

    subject = f"Gaceta Miavent: {len(selected)} planes comunitarios gratis en Miami para esta semana"

    # 1. Cuerpo en Texto Plano
    text_lines = [
        "MIAVENT · Gaceta Semanal de Eventos Comunitarios en Miami",
        "========================================================",
        f"Hola {subscriber_email},",
        "",
        "Aquí tienes la selección semanal de planes 100% gratuitos cerca de ti:",
        ""
    ]

    for idx, ev in enumerate(selected, 1):
        v_name = ev.get("venue", {}).get("name", "Miami Venue")
        start_utc = ev.get("start_utc", "")
        cat = ev.get("category", "Comunidad")
        url = ev.get("url", "https://miavent.miami")

        text_lines.append(f"{idx}. {ev.get('title')}")
        text_lines.append(f"   Lugar: {v_name}")
        text_lines.append(f"   Fecha: {start_utc}")
        text_lines.append(f"   Categoría: {cat}")
        text_lines.append(f"   Enlace oficial: {url}")
        text_lines.append("")

    text_lines.append("--------------------------------------------------------")
    text_lines.append("Recibes este correo porque te suscribiste a Miavent.")
    text_lines.append(f"Para cancelar tu suscripción haz clic aquí: {unsub_url}")
    text_body = "\n".join(text_lines)

    # 2. Cuerpo en HTML
    items_html = []
    for ev in selected:
        v_name = html.escape(ev.get("venue", {}).get("name", "Miami Venue"))
        title_esc = html.escape(ev.get("title", "Evento"))
        desc_esc = html.escape((ev.get("description") or "")[:140])
        cat_esc = html.escape(ev.get("category", "Comunidad"))
        url_esc = html.escape(ev.get("url", "https://miavent.miami"))
        start_esc = html.escape(ev.get("start_utc", ""))

        item_block = f"""
        <div style="background-color: #13171F; border: 1px solid #242C3A; border-radius: 12px; padding: 16px; margin-bottom: 16px;">
          <div style="display: inline-block; background-color: #022C22; color: #00E599; font-weight: bold; font-size: 11px; padding: 3px 8px; border-radius: 999px; margin-bottom: 8px;">100% GRATIS · {cat_esc}</div>
          <h3 style="color: #F3F6FA; margin: 0 0 8px 0; font-size: 16px;">{title_esc}</h3>
          <p style="color: #94A3B8; font-size: 13px; margin: 0 0 12px 0;">{desc_esc}...</p>
          <div style="color: #64748B; font-size: 12px; margin-bottom: 12px;">📍 {v_name} | 🕒 {start_esc}</div>
          <a href="{url_esc}" style="color: #FF385C; font-weight: bold; font-size: 13px; text-decoration: none;">Reservar gratis en la fuente oficial &rarr;</a>
        </div>
        """
        items_html.append(item_block)

    events_html_content = "\n".join(items_html)

    html_body = f"""<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>{html.escape(subject)}</title>
</head>
<body style="background-color: #090B0E; color: #F3F6FA; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; padding: 24px; margin: 0;">
  <div style="max-width: 600px; margin: 0 auto; background-color: #090B0E;">
    <div style="text-align: center; padding-bottom: 24px; border-bottom: 1px solid #242C3A;">
      <h1 style="color: #FFFFFF; font-size: 26px; font-weight: 900; margin: 0; letter-spacing: -0.5px;">MIAVENT <span style="background: linear-gradient(90deg, #FF385C, #6366F1); -webkit-background-clip: text; color: transparent; font-size: 12px; font-weight: 800; padding: 2px 6px; border-radius: 4px;">MIAMI</span></h1>
      <p style="color: #94A3B8; font-size: 13px; margin-top: 6px;">Gaceta semanal de eventos comunitarios y culturales en Miami</p>
    </div>

    <div style="padding-top: 24px;">
      {events_html_content}
    </div>

    <div style="text-align: center; padding-top: 24px; border-top: 1px solid #242C3A; color: #64748B; font-size: 12px;">
      <p style="margin-bottom: 8px;">Miavent agrega eventos comunitarios en Miami sin comisiones ni anuncios.</p>
      <p style="margin: 0;"><a href="{html.escape(unsub_url)}" style="color: #94A3B8; text-decoration: underline;">Cancelar suscripción al boletín</a></p>
    </div>
  </div>
</body>
</html>"""

    return {
        "subscriber_email": subscriber_email,
        "subject": subject,
        "event_count": len(selected),
        "text_body": text_body,
        "html_body": html_body,
        "unsubscribe_url": unsub_url,
    }

if __name__ == "__main__":
    digest = generate_newsletter_digest("residente@kendall.miami", preferred_zones=["Kendall", "FIU"])
    print(f"[newsletter] Generado boletín '{digest['subject']}' con {digest['event_count']} eventos.")
    print(f"[newsletter] Enlace de baja: {digest['unsubscribe_url']}")
