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

MIAMI_BEACH_DEFAULT_LAT = 25.7907
MIAMI_BEACH_DEFAULT_LNG = -80.1300
MIAMI_BEACH_DEFAULT_VENUE = "Miami Beach Cultural Venue"
MIAMI_BEACH_DEFAULT_ADDRESS = "Miami Beach, FL 33139"

def _clean_html(text: str) -> str:
    if not text:
        return ""
    clean = re.sub(r"<[^>]+>", " ", text)
    return re.sub(r"\s+", " ", clean).strip()

def _parse_date_utc(date_str: str) -> str:
    if not date_str:
        return datetime.now(timezone.utc).isoformat()
    try:
        # Si ya contiene 'T', parsear como ISO
        if "T" in date_str:
            dt = datetime.fromisoformat(date_str)
        else:
            dt = datetime.strptime(date_str, "%Y-%m-%d %H:%M:%S")
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        else:
            dt = dt.astimezone(timezone.utc)
        return dt.isoformat()
    except Exception:
        return datetime.now(timezone.utc).isoformat()

def extract_canonical_events_from_miami_beach_json(data) -> list[dict]:
    """Parsea el payload JSON de Tribe Events API de Miami Beach."""
    events_raw = []
    if isinstance(data, dict):
        events_raw = data.get("events", [])
    elif isinstance(data, list):
        events_raw = data

    now_iso = datetime.now(timezone.utc).isoformat()
    canonical_list = []

    for ev in events_raw:
        if not isinstance(ev, dict):
            continue

        ev_id = str(ev.get("id", ""))
        source_id = f"mb_{ev_id}"
        doc_id = f"miami_beach:{source_id}"

        title = ev.get("title") or "Evento en Miami Beach"
        title_norm = normalize_title(title)

        raw_desc = ev.get("description") or ev.get("excerpt") or ""
        desc_text = _clean_html(raw_desc)

        cost = str(ev.get("cost") or "").strip().lower()
        is_free_val = 1
        if cost and cost not in ("free", "$0", "0", "0.00", "gratis", ""):
            is_free_val = 0

        price_min = 0.0 if is_free_val == 1 else None

        venue_obj = ev.get("venue") or {}
        venue_name = venue_obj.get("venue") or MIAMI_BEACH_DEFAULT_VENUE
        street = venue_obj.get("address")
        venue_address = f"{street}, {venue_obj.get('city', 'Miami Beach')}" if street else MIAMI_BEACH_DEFAULT_ADDRESS

        lat = venue_obj.get("geo_lat")
        lng = venue_obj.get("geo_lng")

        try:
            lat = float(lat) if lat is not None else None
            lng = float(lng) if lng is not None else None
        except (ValueError, TypeError):
            lat, lng = None, None

        if lat is None or lng is None:
            lat = MIAMI_BEACH_DEFAULT_LAT
            lng = MIAMI_BEACH_DEFAULT_LNG

        geohash7 = encode_geohash(lat, lng, precision=7)

        category = "Música & Cultura"
        cats = ev.get("categories", [])
        if cats and isinstance(cats, list) and len(cats) > 0:
            category = cats[0].get("name", category)

        url = ev.get("url") or "https://events.miamibeachfl.gov"
        image_url = None
        if "image" in ev and isinstance(ev["image"], dict):
            image_url = ev["image"].get("url")

        date_utc_str = ev.get("date_utc") or ev.get("start_date")
        start_utc = _parse_date_utc(date_utc_str)
        end_utc = _parse_date_utc(ev.get("end_date")) if ev.get("end_date") else None

        canonical = {
            "id": doc_id,
            "source": "miami_beach",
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

def ingest_miami_beach_file(json_file_path: str, db_path: str = DB_PATH) -> int:
    """Ingiere un fichero JSON grabado de la API de Miami Beach en SQLite."""
    init_db(db_path)
    with open(json_file_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    canonical_events = extract_canonical_events_from_miami_beach_json(data)
    for ev in canonical_events:
        upsert_event(ev, db_path)

    return len(canonical_events)

if __name__ == "__main__":
    fixture_path = os.path.join(os.path.dirname(__file__), "tests", "fixtures", "miami_beach_events_page1.json")
    if os.path.exists(fixture_path):
        count = ingest_miami_beach_file(fixture_path)
        print(f"[ingest_miami_beach] Ingestados con éxito {count} eventos de Miami Beach desde {fixture_path}")
    else:
        print(f"[ingest_miami_beach] Error: no se encontró el fichero fixture {fixture_path}")
