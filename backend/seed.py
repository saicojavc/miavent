import json
import os
from datetime import datetime, timedelta, timezone
from db import init_db, upsert_source, upsert_event, encode_geohash, normalize_title, DB_PATH
from ingest_fiu import ingest_fiu_file
from ingest_miami_beach import ingest_miami_beach_file

def seed(db_path: str = DB_PATH, include_real_sources: bool = False):
    init_db(db_path)

    # 1. Fuentes conocidas
    sources = [
        {
            "id": "fiu_localist",
            "name": "Florida International University (Localist)",
            "url": "https://calendar.fiu.edu/api/2/events",
            "type": "localist_api",
            "enabled": 1,
            "last_run": datetime.now(timezone.utc).isoformat(),
            "events_found": 25,
        },
        {
            "id": "miami_beach",
            "name": "Miami Beach Events (Tribe WordPress)",
            "url": "https://events.miamibeachfl.gov/wp-json/tribe/events/v1/events",
            "type": "tribe_wordpress",
            "enabled": 1,
            "last_run": datetime.now(timezone.utc).isoformat(),
            "events_found": 2,
        },
        {
            "id": "mdpls",
            "name": "Miami-Dade Public Library System",
            "url": "https://mdpls.org/events",
            "type": "library_rss",
            "enabled": 1,
            "last_run": None,
            "events_found": 1,
        },
        {
            "id": "mock_eventbrite",
            "name": "Eventbrite Community Miami (Mock)",
            "url": "https://eventbrite.com/d/fl--miami/free--events/",
            "type": "mock",
            "enabled": 1,
            "last_run": datetime.now(timezone.utc).isoformat(),
            "events_found": 3,
        },
        {
            "id": "mock_luma",
            "name": "Luma Miami Feed (Mock)",
            "url": "https://lu.ma/miami",
            "type": "mock",
            "enabled": 1,
            "last_run": datetime.now(timezone.utc).isoformat(),
            "events_found": 2,
        },
        {
            "id": "mock_meetup",
            "name": "Meetup Developers Miami (Mock)",
            "url": "https://meetup.com/find/us--fl--miami/",
            "type": "mock",
            "enabled": 1,
            "last_run": datetime.now(timezone.utc).isoformat(),
            "events_found": 1,
        },
    ]

    for s in sources:
        upsert_source(s, db_path)

    # 2. Eventos mock base
    now = datetime.now(timezone.utc)
    today_iso = now.isoformat()

    def dt(days=0, hours=0, minutes=0):
        return (now + timedelta(days=days, hours=hours, minutes=minutes)).isoformat()

    mock_events = [
        # Evento 1: Kendall Farmers Market (Eventbrite)
        {
            "id": "mock_eventbrite:eb-01",
            "source": "mock_eventbrite",
            "source_id": "eb-01",
            "title": "Kendall Community Farmers & Makers Market",
            "title_normalized": normalize_title("Kendall Community Farmers & Makers Market"),
            "description": "Mercado de agricultores y creadores locales en Kendall. Entrada libre, productos frescos, degustaciones y música acústica en vivo.",
            "start_utc": dt(days=1, hours=2),
            "end_utc": dt(days=1, hours=6),
            "timezone": "America/New_York",
            "is_free": 1,
            "price_min": None,
            "venue_name": "Indian Hammocks Park (Kendall)",
            "venue_address": "11395 SW 79th St, Miami, FL 33173",
            "venue_lat": 25.6945,
            "venue_lng": -80.3789,
            "venue_geohash7": encode_geohash(25.6945, -80.3789),
            "category": "Mercados & Gastro",
            "url": "https://eventbrite.com/e/kendall-farmers-market-free-admission",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": json.dumps([
                {
                    "source": "mock_luma",
                    "source_id": "lu-01",
                    "title": "Kendall Community Farmers and Makers Market - Free Admission",
                    "url": "https://lu.ma/kendall-makers-market",
                    "match_score": 0.88
                }
            ])
        },
        # Evento 2: Python FIU (Eventbrite)
        {
            "id": "mock_eventbrite:eb-02",
            "source": "mock_eventbrite",
            "source_id": "eb-02",
            "title": "Python Miami Devs: Construyendo con LLMs Locales",
            "title_normalized": normalize_title("Python Miami Devs: Construyendo con LLMs Locales"),
            "description": "Charla técnica y taller práctico sobre despliegue de modelos de lenguaje en hardware local, agentes y pipelines autónomos.",
            "start_utc": dt(days=2, hours=4),
            "end_utc": dt(days=2, hours=6),
            "timezone": "America/New_York",
            "is_free": 1,
            "price_min": None,
            "venue_name": "FIU Engineering Center - Room 1100",
            "venue_address": "10555 W Flagler St, Miami, FL 33174",
            "venue_lat": 25.7681,
            "venue_lng": -80.3683,
            "venue_geohash7": encode_geohash(25.7681, -80.3683),
            "category": "Tecnología & IA",
            "url": "https://eventbrite.com/e/python-miami-llms-fiu",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": json.dumps([
                {
                    "source": "mock_meetup",
                    "source_id": "mu-01",
                    "title": "Python Miami Developers: Construyendo con LLMs Locales en FIU",
                    "url": "https://meetup.com/python-miami/events/2991029",
                    "match_score": 0.91
                }
            ])
        },
        # Evento 3: Wynwood Tech Mixer (Luma)
        {
            "id": "mock_luma:lu-02",
            "source": "mock_luma",
            "source_id": "lu-02",
            "title": "Wynwood Tech Founders & Builders Mixer",
            "title_normalized": normalize_title("Wynwood Tech Founders & Builders Mixer"),
            "description": "Encuentro relajado para desarrolladores, diseñadores y creadores de software en The LAB Miami. Cervezas artesanales de cortesía.",
            "start_utc": dt(days=3, hours=6),
            "end_utc": dt(days=3, hours=9),
            "timezone": "America/New_York",
            "is_free": 1,
            "price_min": None,
            "venue_name": "The LAB Miami Coworking",
            "venue_address": "400 NW 26th St, Miami, FL 33127",
            "venue_lat": 25.8016,
            "venue_lng": -80.2012,
            "venue_geohash7": encode_geohash(25.8016, -80.2012),
            "category": "Startups & Redes",
            "url": "https://lu.ma/wynwood-builders-mixer",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": "[]"
        },
        # Evento 4: Brickell Jazz Under the Stars (Eventbrite)
        {
            "id": "mock_eventbrite:eb-03",
            "source": "mock_eventbrite",
            "source_id": "eb-03",
            "title": "Brickell Jazz & Art Under the Stars",
            "title_normalized": normalize_title("Brickell Jazz & Art Under the Stars"),
            "description": "Concierto de jazz en vivo al aire libre en la plaza central de Brickell. Asientos por orden de llegada y expo de artistas emergentes.",
            "start_utc": dt(days=4, hours=7),
            "end_utc": dt(days=4, hours=10),
            "timezone": "America/New_York",
            "is_free": 1,
            "price_min": None,
            "venue_name": "Brickell City Centre Plaza",
            "venue_address": "701 S Miami Ave, Miami, FL 33130",
            "venue_lat": 25.7668,
            "venue_lng": -80.1931,
            "venue_geohash7": encode_geohash(25.7668, -80.1931),
            "category": "Música & Cultura",
            "url": "https://eventbrite.com/e/brickell-jazz-under-stars",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": "[]"
        },
        # Evento 5: Conferencia Inmobiliaria (Evento de pago)
        {
            "id": "mock_eventbrite:eb-04",
            "source": "mock_eventbrite",
            "source_id": "eb-04",
            "title": "Conferencia de Inversión Inmobiliaria Miami 2026",
            "title_normalized": normalize_title("Conferencia de Inversión Inmobiliaria Miami 2026"),
            "description": "Seminario profesional con paneles de expertos y networking corporativo.",
            "start_utc": dt(days=5, hours=1),
            "end_utc": dt(days=5, hours=5),
            "timezone": "America/New_York",
            "is_free": 0,
            "price_min": 149.0,
            "venue_name": "Brickell City Centre Plaza",
            "venue_address": "701 S Miami Ave, Miami, FL 33130",
            "venue_lat": 25.7668,
            "venue_lng": -80.1931,
            "venue_geohash7": encode_geohash(25.7668, -80.1931),
            "category": "Negocios",
            "url": "https://eventbrite.com/e/miami-real-estate-summit-paid",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": "[]"
        },
        # Evento 6: Club de Lectura Coral Gables (Meetup)
        {
            "id": "mock_meetup:mu-02",
            "source": "mock_meetup",
            "source_id": "mu-02",
            "title": "Coral Gables Sunday Book Discussion & Coffee",
            "title_normalized": normalize_title("Coral Gables Sunday Book Discussion & Coffee"),
            "description": "Discusión mensual abierta de literatura contemporánea iberoamericana y tertulia de café.",
            "start_utc": dt(days=6, hours=3),
            "end_utc": dt(days=6, hours=5),
            "timezone": "America/New_York",
            "is_free": 1,
            "price_min": None,
            "venue_name": "Books & Books Coral Gables",
            "venue_address": "265 Aragon Ave, Coral Gables, FL 33134",
            "venue_lat": 25.7505,
            "venue_lng": -80.2582,
            "venue_geohash7": encode_geohash(25.7505, -80.2582),
            "category": "Música & Cultura",
            "url": "https://meetup.com/coral-gables-books/events/1029384",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": "[]"
        },
        # Evento 7: Taller de Robótica Juvenil (MDPLS Mock)
        {
            "id": "mdpls:md-01",
            "source": "mdpls",
            "source_id": "md-01",
            "title": "Taller de Introducción a la Robótica y Scratch",
            "title_normalized": normalize_title("Taller de Introducción a la Robótica y Scratch"),
            "description": "Taller gratuito para jóvenes impartido por la biblioteca sucursal de Kendall. Materiales incluidos.",
            "start_utc": dt(days=7, hours=2),
            "end_utc": dt(days=7, hours=4),
            "timezone": "America/New_York",
            "is_free": 1,
            "price_min": None,
            "venue_name": "Kendall Branch Library",
            "venue_address": "9101 SW 97th Ave, Miami, FL 33176",
            "venue_lat": 25.6841,
            "venue_lng": -80.3524,
            "venue_geohash7": encode_geohash(25.6841, -80.3524),
            "category": "Comunidad",
            "url": "https://mdpls.org/event/kendall-robotics-workshop",
            "image_url": None,
            "first_seen": today_iso,
            "last_seen": today_iso,
            "status": "active",
            "alternate_sources": "[]"
        }
    ]

    for ev in mock_events:
        upsert_event(ev, db_path)

    # 3. Ingesta opcional de fuentes reales desde fixtures
    if include_real_sources:
        fiu_fixture = os.path.join(os.path.dirname(__file__), "tests", "fixtures", "fiu_events_page1.json")
        if os.path.exists(fiu_fixture):
            fiu_count = ingest_fiu_file(fiu_fixture, db_path)
            print(f"[seed] Ingestados {fiu_count} eventos reales desde FIU Localist API.")

        mb_fixture = os.path.join(os.path.dirname(__file__), "tests", "fixtures", "miami_beach_events_page1.json")
        if os.path.exists(mb_fixture):
            mb_count = ingest_miami_beach_file(mb_fixture, db_path)
            print(f"[seed] Ingestados {mb_count} eventos reales desde Miami Beach Tribe Events API.")

    print(f"[seed] Base de datos de Miami poblada con éxito en {db_path}.")

if __name__ == "__main__":
    seed(include_real_sources=True)
