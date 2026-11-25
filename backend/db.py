import json
import math
import os
import re
import sqlite3
import unicodedata
from datetime import datetime, timezone

DB_PATH = os.environ.get("MIAVENT_DB", os.path.join(os.path.dirname(__file__), "events.db"))

def encode_geohash(latitude: float, longitude: float, precision: int = 7) -> str:
    """Codificador Geohash base32 determinista."""
    base32 = "0123456789bcdefghjkmnpqrstuvwxyz"
    min_lat, max_lat = -90.0, 90.0
    min_lng, max_lng = -180.0, 180.0
    out = []
    is_even = True
    bit = 0
    ch = 0

    while len(out) < precision:
        if is_even:
            mid = (min_lng + max_lng) / 2.0
            if longitude >= mid:
                ch |= (1 << (4 - bit))
                min_lng = mid
            else:
                max_lng = mid
        else:
            mid = (min_lat + max_lat) / 2.0
            if latitude >= mid:
                ch |= (1 << (4 - bit))
                min_lat = mid
            else:
                max_lat = mid

        is_even = not is_even
        if bit < 4:
            bit += 1
        else:
            out.append(base32[ch])
            bit = 0
            ch = 0

    return "".join(out)

def haversine_miles(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Calcula distancia en millas entre dos coordenadas geográficas."""
    earth_radius_miles = 3958.8
    d_lat = math.radians(lat2 - lat1)
    d_lon = math.radians(lon2 - lon1)
    a = (math.sin(d_lat / 2.0) ** 2 +
         math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) *
         math.sin(d_lon / 2.0) ** 2)
    c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))
    return earth_radius_miles * c

def normalize_title(title: str) -> str:
    """Normaliza texto: minúsculas, sin acentos y sin puntuación."""
    s = unicodedata.normalize("NFKD", title.lower())
    s = "".join(ch for ch in s if not unicodedata.combining(ch))
    s = re.sub(r"[^\w\s]", " ", s)
    return re.sub(r"\s+", " ", s).strip()

def get_connection(db_path: str = DB_PATH) -> sqlite3.Connection:
    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    return conn

def init_db(db_path: str = DB_PATH):
    """Crea las tablas canónicas 'sources' y 'events'."""
    conn = get_connection(db_path)
    cur = conn.cursor()

    cur.execute("""
    CREATE TABLE IF NOT EXISTS sources (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        url TEXT,
        type TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        last_run TEXT,
        events_found INTEGER DEFAULT 0
    )
    """)

    cur.execute("""
    CREATE TABLE IF NOT EXISTS events (
        id TEXT PRIMARY KEY,
        source TEXT NOT NULL,
        source_id TEXT NOT NULL,
        title TEXT NOT NULL,
        title_normalized TEXT NOT NULL,
        description TEXT,
        start_utc TEXT NOT NULL,
        end_utc TEXT,
        timezone TEXT NOT NULL DEFAULT 'America/New_York',
        is_free INTEGER NOT NULL DEFAULT 1,
        price_min REAL,
        venue_name TEXT NOT NULL,
        venue_address TEXT,
        venue_lat REAL,
        venue_lng REAL,
        venue_geohash7 TEXT,
        category TEXT,
        url TEXT NOT NULL,
        image_url TEXT,
        first_seen TEXT NOT NULL,
        last_seen TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        alternate_sources TEXT DEFAULT '[]',
        UNIQUE(source, source_id)
    )
    """)

    cur.execute("CREATE INDEX IF NOT EXISTS idx_events_start ON events(start_utc)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_events_status ON events(status)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_events_geohash ON events(venue_geohash7)")

    conn.commit()
    conn.close()

def upsert_source(source: dict, db_path: str = DB_PATH):
    conn = get_connection(db_path)
    cur = conn.cursor()
    cur.execute("""
    INSERT INTO sources (id, name, url, type, enabled, last_run, events_found)
    VALUES (:id, :name, :url, :type, :enabled, :last_run, :events_found)
    ON CONFLICT(id) DO UPDATE SET
        name = excluded.name,
        url = excluded.url,
        type = excluded.type,
        enabled = excluded.enabled,
        last_run = excluded.last_run,
        events_found = excluded.events_found
    """, source)
    conn.commit()
    conn.close()

def upsert_event(ev: dict, db_path: str = DB_PATH):
    conn = get_connection(db_path)
    cur = conn.cursor()
    cur.execute("""
    INSERT INTO events (
        id, source, source_id, title, title_normalized, description,
        start_utc, end_utc, timezone, is_free, price_min,
        venue_name, venue_address, venue_lat, venue_lng, venue_geohash7,
        category, url, image_url, first_seen, last_seen, status, alternate_sources
    ) VALUES (
        :id, :source, :source_id, :title, :title_normalized, :description,
        :start_utc, :end_utc, :timezone, :is_free, :price_min,
        :venue_name, :venue_address, :venue_lat, :venue_lng, :venue_geohash7,
        :category, :url, :image_url, :first_seen, :last_seen, :status, :alternate_sources
    )
    ON CONFLICT(id) DO UPDATE SET
        title = excluded.title,
        title_normalized = excluded.title_normalized,
        description = excluded.description,
        start_utc = excluded.start_utc,
        end_utc = excluded.end_utc,
        timezone = excluded.timezone,
        is_free = excluded.is_free,
        price_min = excluded.price_min,
        venue_name = excluded.venue_name,
        venue_address = excluded.venue_address,
        venue_lat = excluded.venue_lat,
        venue_lng = excluded.venue_lng,
        venue_geohash7 = excluded.venue_geohash7,
        category = excluded.category,
        url = excluded.url,
        image_url = excluded.image_url,
        last_seen = excluded.last_seen,
        status = excluded.status,
        alternate_sources = excluded.alternate_sources
    """, ev)
    conn.commit()
    conn.close()

def query_events(lat: float = None, lng: float = None, radius_miles: float = None,
                 free_only: bool = True, db_path: str = DB_PATH) -> list[dict]:
    """Consulta eventos en formato de contrato canónico con filtrado de radio y precio."""
    conn = get_connection(db_path)
    cur = conn.cursor()

    sql = "SELECT * FROM events WHERE status = 'active'"
    params = []
    if free_only:
        sql += " AND is_free = 1"
    sql += " ORDER BY start_utc ASC"

    cur.execute(sql, params)
    rows = cur.fetchall()
    conn.close()

    results = []
    for row in rows:
        r = dict(row)
        ev_lat = r["venue_lat"]
        ev_lng = r["venue_lng"]

        distance = None
        if lat is not None and lng is not None and ev_lat is not None and ev_lng is not None:
            distance = haversine_miles(lat, lng, ev_lat, ev_lng)
            if radius_miles is not None and distance > radius_miles:
                continue

        # Formato de contrato canónico (Sección 4 del documento)
        item = {
            "id": r["id"],
            "source": r["source"],
            "source_id": r["source_id"],
            "title": r["title"],
            "title_normalized": r["title_normalized"],
            "description": r["description"] or "",
            "start_utc": r["start_utc"],
            "end_utc": r["end_utc"],
            "timezone": r["timezone"],
            "is_free": bool(r["is_free"]),
            "price_min": r["price_min"],
            "venue": {
                "name": r["venue_name"],
                "address": r["venue_address"] or "",
                "lat": ev_lat,
                "lng": ev_lng,
                "geohash7": r["venue_geohash7"] or "",
                "distance_miles": round(distance, 2) if distance is not None else None
            },
            "category": r["category"] or "general",
            "url": r["url"],
            "image_url": r["image_url"],
            "first_seen": r["first_seen"],
            "last_seen": r["last_seen"],
            "status": r["status"],
            "alternate_sources": json.loads(r["alternate_sources"] or "[]")
        }
        results.append(item)

    return results
