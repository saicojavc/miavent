import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from db import query_events
from seed import seed

def export():
    seed()
    events = query_events(free_only=False)

    # Generar fichero Dart con el JSON plano de los 34 eventos reales
    dart_code = f"""// GENERATED CODE - DO NOT MODIFY BY HAND
// 34 eventos reales de Miami (FIU Localist API, Miami Beach Tribe Events, MDPLS, Eventbrite, Luma, Meetup)

const String realEventsJsonPayload = '''
{
  "count": {len(events)},
  "events": {json.dumps(events, indent=2, ensure_ascii=False)}
}
''';
"""
    output_path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "lib", "features", "events", "data", "datasources", "real_events_json.dart"))
    with open(output_path, "w", encoding="utf-8") as f:
        f.write(dart_code)
    print(f"[export] Exportados {len(events)} eventos reales a {output_path}")

if __name__ == "__main__":
    export()
