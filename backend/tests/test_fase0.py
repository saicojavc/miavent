import json
import os
import sys
import tempfile
import unittest

# Asegura que backend esté en el sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from db import init_db, query_events, get_connection
from seed import seed

class TestFase0Backend(unittest.TestCase):
    def setUp(self):
        # Crear base de datos temporal en cada test
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = os.path.join(self.temp_dir.name, "test_events.db")
        seed(self.db_path)

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_01_tablas_creadas_y_fuentes_inicializadas(self):
        """Verifica que las tablas 'sources' y 'events' existan con datos iniciales."""
        conn = get_connection(self.db_path)
        cur = conn.cursor()

        cur.execute("SELECT COUNT(*) FROM sources")
        source_count = cur.fetchone()[0]
        self.assertGreaterEqual(source_count, 5, "Deben existir al menos 5 fuentes registradas")

        cur.execute("SELECT COUNT(*) FROM events")
        event_count = cur.fetchone()[0]
        self.assertEqual(event_count, 7, "Deben existir exactamente los 7 eventos iniciales")
        conn.close()

    def test_02_contrato_canonico_completo(self):
        """Verifica que cada evento cumpla estrictamente con la estructura canónica (Sección 4)."""
        events = query_events(free_only=False, db_path=self.db_path)
        self.assertEqual(len(events), 7)

        required_keys = {
            "id", "source", "source_id", "title", "title_normalized",
            "description", "start_utc", "end_utc", "timezone",
            "is_free", "price_min", "venue", "category",
            "url", "image_url", "first_seen", "last_seen", "status",
            "alternate_sources"
        }

        required_venue_keys = {"name", "address", "lat", "lng", "geohash7", "distance_miles"}

        for ev in events:
            # Clave compuesta source:source_id
            self.assertEqual(ev["id"], f"{ev['source']}:{ev['source_id']}")
            self.assertTrue(required_keys.issubset(ev.keys()), f"Faltan campos en evento: {ev.keys()}")
            self.assertEqual(ev["timezone"], "America/New_York", "La zona horaria debe ser America/New_York")
            self.assertTrue(required_venue_keys.issubset(ev["venue"].keys()))
            self.assertEqual(len(ev["venue"]["geohash7"]), 7, "Geohash debe tener precisión 7")

    def test_03_filtro_precio_gratis(self):
        """Verifica que el filtro 'free_only=True' excluya eventos de pago."""
        free_events = query_events(free_only=True, db_path=self.db_path)
        all_events = query_events(free_only=False, db_path=self.db_path)

        self.assertEqual(len(all_events), 7)
        self.assertEqual(len(free_events), 6, "Debe haber 6 eventos gratis y 1 de pago excluido")
        for ev in free_events:
            self.assertTrue(ev["is_free"])

    def test_04_filtro_radio_kendall(self):
        """Verifica que la consulta por radio filtre correctamente la distancia geográfica."""
        # Coordenadas Kendall (25.6792, -80.3178) con radio 3 millas
        kendall_events = query_events(
            lat=25.6792,
            lng=-80.3178,
            radius_miles=3.0,
            free_only=True,
            db_path=self.db_path
        )

        self.assertGreater(len(kendall_events), 0)
        for ev in kendall_events:
            dist = ev["venue"]["distance_miles"]
            self.assertIsNotNone(dist)
            self.assertLessEqual(dist, 3.0, f"Evento {ev['title']} fuera de radio: {dist} mi")

    def test_05_deduplicacion_preserva_fuentes_alternativas(self):
        """Verifica que los eventos con alternate_sources conserven el registro de coincidencias."""
        events = query_events(free_only=False, db_path=self.db_path)
        farmers_market = next(e for e in events if "Farmers" in e["title"])

        self.assertGreaterEqual(len(farmers_market["alternate_sources"]), 1)
        alt = farmers_market["alternate_sources"][0]
        self.assertEqual(alt["source"], "mock_luma")
        self.assertGreater(alt["match_score"], 0.80)

if __name__ == "__main__":
    unittest.main()
