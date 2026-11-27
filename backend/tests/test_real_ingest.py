import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from db import init_db, query_events
from ingest_fiu import ingest_fiu_file
from ingest_miami_beach import ingest_miami_beach_file
from seed import seed

class TestRealDataIngestion(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = os.path.join(self.temp_dir.name, "test_real_events.db")
        init_db(self.db_path)
        self.fiu_fixture = os.path.join(os.path.dirname(__file__), "fixtures", "fiu_events_page1.json")
        self.mb_fixture = os.path.join(os.path.dirname(__file__), "fixtures", "miami_beach_events_page1.json")

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_01_miami_beach_ingest(self):
        """Verifica que la ingesta de Miami Beach procese correctamente el payload Tribe Events."""
        count = ingest_miami_beach_file(self.mb_fixture, self.db_path)
        self.assertEqual(count, 2, "Debe ingestar exactamente los 2 eventos del fixture de Miami Beach")

        events = query_events(free_only=False, db_path=self.db_path)
        self.assertEqual(len(events), 2)
        for ev in events:
            self.assertEqual(ev["source"], "miami_beach")
            self.assertTrue(ev["id"].startswith("miami_beach:"))
            self.assertEqual(ev["timezone"], "America/New_York")
            self.assertEqual(len(ev["venue"]["geohash7"]), 7)

    def test_02_combined_seed_and_sources(self):
        """Verifica que seed() combine fuentes mock, FIU y Miami Beach sin conflictos."""
        seed(self.db_path)
        ingest_fiu_file(self.fiu_fixture, self.db_path)
        ingest_miami_beach_file(self.mb_fixture, self.db_path)

        events = query_events(free_only=False, db_path=self.db_path)
        self.assertGreaterEqual(len(events), 9, "Debe haber al menos 9 eventos combinados en la BD")

        sources = {ev["source"] for ev in events}
        self.assertIn("fiu_localist", sources)
        self.assertIn("miami_beach", sources)

if __name__ == "__main__":
    unittest.main()
