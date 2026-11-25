import json
import os
import re
import sys
from datetime import datetime, timezone

from db import (
    DB_PATH,
    encode_geohash,
    init_db,
    normalize_title,
    upsert_event,
)

FIU_DEFAULT_LAT = 25.7562
FIU_DEFAULT_LNG = -80.3754
FIU_DEFAULT_VENUE = "FIU Modesto A. Maidique Campus (MMC)"
FIU_DEFAULT_ADDRESS = "11200 SW 8th St, Miami, FL 33199"

def _clean_html(text: str) -> str:
    if not text:
        return ""
    clean = re.sub(r"<[^>]+>", " ", text)
    return re.sub(r"\s+", " ", clean).strip()

def _parse_utc_iso(dt_str: str) -> str:
    """Convierte cadenas ISO-8601 con cualquier offset a formato UTC ISO-8601 (Z)."""
    if not dt_str:
        return datetime.now(timezone.utc).isoformat()
    try:
        dt = datetime.fromisoformat(dt_str)
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        else:
            dt = dt.astimezone(timezone.utc)
        return dt.isoformat()
    except Exception:
        return datetime.now(timezone.utc).isoformat()

def extract_canonical_events_from_fiu_json(data) -> list[dict]:
    """Parsea el payload JSON de FIU Localist API y desglosa cada event_instance."""
    events_raw = []
    if isinstance(data, dict):
        events_raw = data.get("events", [])
    elif isinstance(data, list):
        events_raw = data

    now_iso = datetime.now(timezone.utc).isoformat()
    canonical_list = []

    for item in events_raw:
        ev = item.get("event", item) if isinstance(item, dict) else {}
        if not ev:
            continue

        event_id = str(ev.get("id", ""))
        title = ev.get("title") or "Evento FIU"
        title_norm = normalize_title(title)

        desc_text = ev.get("description_text") or _clean_html(ev.get("description", ""))

        is_free_val = 1 if ev.get("free", False) else 0
        ticket_cost = ev.get("ticket_cost")
        if ticket_cost and str(ticket_cost).strip().lower() in ("free", "$0", "0", "0.00", "gratis"):
            is_free_val = 1

        price_min = 0.0 if is_free_val == 1 else None

        # Geolocalización y Venue
        geo = ev.get("geo") or {}
        lat = geo.get("latitude")
        lng = geo.get("longitude")

        try:
            lat = float(lat) if lat is not None else None
            lng = float(lng) if lng is not None else None
        except (ValueError, TypeError):
            lat, lng = None, None

        if lat is None or lng is None:
            lat = FIU_DEFAULT_LAT
            lng = FIU_DEFAULT_LNG

        geohash7 = encode_geohash(lat, lng, precision=7)

        venue_name = ev.get("location_name") or ev.get("location") or FIU_DEFAULT_VENUE
        street = geo.get("street") or ev.get("address")
        venue_address = street if street else FIU_DEFAULT_ADDRESS

        # Categorías / Departamentos
        category = "Académico & Comunidad"
        deps = ev.get("departments", [])
        if deps and isinstance(deps, list) and len(deps) > 0:
            category = deps[0].get("name", category)
        else:
            filters = ev.get("filters", {})
            event_types = filters.get("event_types", [])
            if event_types and isinstance(event_types, list) and len(event_types) > 0:
                category = event_types[0].get("name", category)

        url = ev.get("localist_url") or ev.get("ticket_url") or "https://calendar.fiu.edu"
        image_url = ev.get("photo_url")

        # Desglose de instancias
        instances = ev.get("event_instances", [])
        if not instances or not isinstance(instances, list):
            instances = [{
                "event_instance": {
                    "id": f"{event_id}_0",
                    "start": ev.get("first_date", now_iso),
                    "end": ev.get("last_date")
                }
            }]

        for inst_obj in instances:
            inst = inst_obj.get("event_instance", inst_obj) if isinstance(inst_obj, dict) else {}
            inst_id = str(inst.get("id", f"{event_id}_inst"))

            source_id = f"fiu_{inst_id}"
            doc_id = f"fiu_localist:{source_id}"

            start_utc = _parse_utc_iso(inst.get("start") or ev.get("first_date"))
            end_utc = _parse_utc_iso(inst.get("end")) if inst.get("end") else None

            canonical = {
                "id": doc_id,
                "source": "fiu_localist",
                "source_id": source_id,
                "title": title,
                "title_normalized": title_norm,
                "description": desc_text,
                "start_utc": start_utc,
                "end_utc": end_utc,
                "timezone": "America/New_York",
                "is_free": is_free_val,
                "price_min": price_min,
                "venue_name": venue_name,
                "venue_address": venue_address,
                "venue_lat": lat,
                "venue_lng": lng,
                "venue_geohash7": geohash7,
                "category": category,
                "url": url,
                "image_url": image_url,
                "first_seen": now_iso,
                "last_seen": now_iso,
                "status": "active",
                "alternate_sources": "[]"
            }

            canonical_list.append(canonical)

    return canonical_list

def ingest_fiu_file(json_file_path: str, db_path: str = DB_PATH) -> int:
    """Ingiere un fichero JSON grabado de la API Localist de FIU en SQLite."""
    init_db(db_path)
    with open(json_file_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    canonical_events = extract_canonical_events_from_fiu_json(data)
    for ev in canonical_events:
        upsert_event(ev, db_path)

    return len(canonical_events)

if __name__ == "__main__":
    fixture_path = os.path.join(os.path.dirname(__file__), "tests", "fixtures", "fiu_events_page1.json")
    if os.path.exists(fixture_path):
        count = ingest_fiu_file(fixture_path)
        print(f"[ingest_fiu] Ingestados con éxito {count} instancias de eventos FIU desde {fixture_path}")
    else:
        print(f"[ingest_fiu] Error: no se encontró el fichero fixture {fixture_path}")
