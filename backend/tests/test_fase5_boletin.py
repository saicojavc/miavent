import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from db import init_db
from newsletter import generate_newsletter_digest
from seed import seed

class TestFase5Newsletter(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory()
        self.db_path = os.path.join(self.temp_dir.name, "test_newsletter_events.db")
        seed(self.db_path, include_real_sources=True)

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_01_generate_newsletter_digest_has_top_events(self):
        """Verifica que la generación del boletín traiga hasta 10 eventos y tenga un asunto descriptivo."""
        email = "vecino@kendall.miami"
        digest = generate_newsletter_digest(email, preferred_zones=["Kendall"], limit=10, db_path=self.db_path)

        self.assertEqual(digest["subscriber_email"], email)
        self.assertGreater(digest["event_count"], 0)
        self.assertLessEqual(digest["event_count"], 10)
        self.assertIn("Gaceta Miavent", digest["subject"])

    def test_02_contains_mandatory_unsubscribe_link(self):
        """Verifica que tanto en texto como en HTML exista el enlace obligatorio de cancelación de suscripción."""
        email = "vecino@kendall.miami"
        digest = generate_newsletter_digest(email, preferred_zones=["Kendall"], limit=10, db_path=self.db_path)

        unsub = digest["unsubscribe_url"]
        self.assertIn("https://miavent.miami/unsubscribe?email=vecino%40kendall.miami", unsub)
        self.assertIn(unsub, digest["text_body"])
        self.assertIn("Cancelar suscripción", digest["html_body"])

    def test_03_html_body_is_valid_and_styled(self):
        """Verifica la estructura HTML del correo y los estilos Midnight Miami."""
        email = "dev@fiu.edu"
        digest = generate_newsletter_digest(email, preferred_zones=["FIU"], limit=5, db_path=self.db_path)

        html_content = digest["html_body"]
        self.assertTrue(html_content.startswith("<!DOCTYPE html>"))
        self.assertIn("MIAVENT", html_content)
        self.assertIn("100% GRATIS", html_content)
        self.assertIn("#090B0E", html_content)

if __name__ == "__main__":
    unittest.main()
