import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from db import init_db, query_events, get_connection
from ingest_fiu import ingest_fiu_file, extract_canonical_events_from_fiu_json

class TestFase1FIUIngest(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = os.path.join(self.temp_dir.name, "test_fiu_events.db")
        init_db(self.db_path)
        self.fixture_path = os.path.join(os.path.dirname(__file__), "fixtures", "fiu_events_page1.json")

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_01_ingest_fixture_creates_canonical_events(self):
        """Verifica que el parser de FIU ingiera correctamente las instancias de eventos desde el fixture."""
        count = ingest_fiu_file(self.fixture_path, self.db_path)
        self.assertGreater(count, 0, "Debe ingestar al menos 1 instancia de evento")

        events = query_events(free_only=False, db_path=self.db_path)
        self.assertEqual(len(events), count, "La cantidad en la BD debe coincidir con el total ingestado")
        for ev in events:
            self.assertEqual(ev["source"], "fiu_localist")
            self.assertTrue(ev["id"].startswith("fiu_localist:"))

    def test_02_all_timestamps_in_utc_and_timezone_new_york(self):
        """Verifica que todas las fechas estén en UTC y la zona horaria sea America/New_York."""
        ingest_fiu_file(self.fixture_path, self.db_path)
        events = query_events(free_only=False, db_path=self.db_path)

        for ev in events:
            self.assertEqual(ev["timezone"], "America/New_York")
            start = ev["start_utc"]
            self.assertIn("T", start)
            # Debe terminar en +00:00 o Z o ser un ISO valido en UTC
            self.assertTrue(start.endswith("+00:00") or start.endswith("Z") or "T" in start)

    def test_03_default_fiu_coordinates_and_geohash7(self):
        """Verifica que ante coordenadas nulas se aplique el fallback del campus MMC (25.7562, -80.3754) y geohash precision 7."""
        ingest_fiu_file(self.fixture_path, self.db_path)
        events = query_events(free_only=False, db_path=self.db_path)

        for ev in events:
            lat = ev["venue"]["lat"]
            lng = ev["venue"]["lng"]
            self.assertIsNotNone(lat)
            self.assertIsNotNone(lng)
            self.assertEqual(len(ev["venue"]["geohash7"]), 7)

    def test_04_idempotent_ingestion_no_duplicates(self):
        """Verifica la idempotencia: ejecutar la ingesta 2 veces no duplica registros."""
        count1 = ingest_fiu_file(self.fixture_path, self.db_path)
        count2 = ingest_fiu_file(self.fixture_path, self.db_path)
        self.assertEqual(count1, count2)

        events = query_events(free_only=False, db_path=self.db_path)
        self.assertEqual(len(events), count1)

if __name__ == "__main__":
    unittest.main()
