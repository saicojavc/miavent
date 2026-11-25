import json
import os
import sys
from http.server import HTTPServer, BaseHTTPRequestHandler
from urllib.parse import urlparse, parse_qs

from db import query_events, get_connection, DB_PATH, init_db

PORT = int(os.environ.get("PORT", 8080))

class MiaventApiHandler(BaseHTTPRequestHandler):
    def _send_cors_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.send_header("Cache-Control", "public, max-age=300")

    def do_OPTIONS(self):
        self.send_response(204)
        self._send_cors_headers()
        self.end_headers()

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path
        params = parse_qs(parsed.query)

        if path == "/health":
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self._send_cors_headers()
            self.end_headers()
            self.wfile.write(json.dumps({"status": "ok", "db": "connected"}).encode("utf-8"))
            return

        if path == "/sources":
            conn = get_connection(DB_PATH)
            cur = conn.cursor()
            cur.execute("SELECT * FROM sources ORDER BY id ASC")
            sources = [dict(r) for r in cur.fetchall()]
            conn.close()

            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self._send_cors_headers()
            self.end_headers()
            self.wfile.write(json.dumps({"sources": sources}, indent=2).encode("utf-8"))
            return

        if path == "/events":
            lat = float(params["lat"][0]) if "lat" in params else None
            lng = float(params["lng"][0]) if "lng" in params else None
            radius = float(params["radius"][0]) if "radius" in params else None
            free_only = params.get("free", ["true"])[0].lower() in ("1", "true", "yes")

            events = query_events(
                lat=lat,
                lng=lng,
                radius_miles=radius,
                free_only=free_only,
                db_path=DB_PATH
            )

            payload = {
                "count": len(events),
                "filters": {
                    "lat": lat,
                    "lng": lng,
                    "radius_miles": radius,
                    "free_only": free_only
                },
                "events": events
            }

            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self._send_cors_headers()
            self.end_headers()
            self.wfile.write(json.dumps(payload, indent=2).encode("utf-8"))
            return

        # 404 para cualquier otra ruta
        self.send_response(404)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self._send_cors_headers()
        self.end_headers()
        self.wfile.write(json.dumps({"error": "not_found", "path": path}).encode("utf-8"))

    def log_message(self, format, *args):
        # Mute logging en consola para no ensuciar salidas de tests
        pass

def run_server(port: int = PORT, db_path: str = DB_PATH):
    init_db(db_path)
    server_address = ("0.0.0.0", port)
    httpd = HTTPServer(server_address, MiaventApiHandler)
    print(f"[backend] Servidor Miavent escuchando en http://localhost:{port}/events")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n[backend] Apagando servidor...")
        httpd.server_close()

if __name__ == "__main__":
    run_server()
