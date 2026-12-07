# Miavent

Discover free events in Miami, in one place.

Miavent is a Flutter app that aggregates free public events across Miami-Dade — university
calendars, city calendars, community listings — deduplicates them, and shows them on a map-first
feed with distance sorting. No ads, no ticket resale: every card links back to the original source.

**Status: early MVP.** The UI, domain model and deduplication engine are real and tested; the feed
currently runs on a local fixture instead of live sources (see [Roadmap](#roadmap)).

## Why

Event discovery in Miami is fragmented: Eventbrite pulled its public search in 2019, Meetup requires
a paid plan for API access, and the institutional calendars (FIU, Miami Beach, Miami-Dade) publish
plain HTML or bespoke JSON with no common format. The result is that the free, local, non-commercial
events — the ones that actually matter for residents — are the hardest to find.

## Stack

- **Flutter / Dart 3** — one codebase for Android, iOS and web.
- **Clean Architecture by feature**: `domain` (entities, repository contracts, pure-Dart services),
  `data` (datasources, repository implementations), `presentation` (controllers, screens, widgets).
- **No state-management framework**: a `ChangeNotifier` controller injected from `main.dart`. The
  domain layer has zero Flutter imports, which is what makes the tests fast.
- **Python backend skeleton** (`backend/`) — stdlib HTTP server + SQLite, CORS enabled, no deps.

```
lib/
├── core/
│   ├── geo/          geohash encoding + haversine distance
│   ├── theme/        design tokens (dark "Midnight Miami")
│   └── utils/        text normalisation + fuzzy matching
├── features/events/
│   ├── domain/       Event, Venue, repository contract, DeduplicationEngine
│   ├── data/         datasources (mock fixture today), repository implementation
│   └── presentation/ EventsController, feed screen, detail screen, cards
└── main.dart
```

## The interesting part: deduplication

The same free event is usually published twice — the university page and the city calendar, with
slightly different titles. `DeduplicationEngine` merges them with three deterministic filters:

1. **Spatial** — geohash precision 7 (~153 m) or euclidean distance under 200 m.
2. **Temporal** — same date and time within ±2 hours.
3. **Title similarity** — normalised text (accents, stopwords, marketing suffixes removed) plus fuzzy
   ratio above a threshold.

No ML, no embeddings: deterministic, explainable, and cheap to test — which is why
`test/deduplication_engine_test.dart` can assert exact merges.

## Run it

```bash
flutter pub get
flutter run -d chrome     # or -d <android-device>
```

Tests:

```bash
dart test/deduplication_engine_test.dart
dart test/geohash_test.dart
dart test/events_controller_test.dart
```

Backend skeleton:

```bash
cd backend && python3 seed.py && python3 server.py   # http://localhost:8080
```

## Roadmap

- [ ] Live ingestion from FIU Localist (`calendar.fiu.edu/api/2/events` — public JSON, no auth) and
      the Miami Beach events API.
- [ ] Persistent store + scheduled ingestion (replace the fixture datasource).
- [ ] Push the "free" filter into the query, not the UI.
- [ ] Email digest for subscribers (double opt-in).
- [ ] Real-world distance: travel time instead of straight-line miles.

## Known issues

The first code review of this project was not kind, and the README says so on purpose: the
free-event filter produced false positives (empty cost was treated as free), the subscription flow
faked success with a delayed future, and the ingestion backend was removed by a refactor. Those are
the first roadmap items — the app is a portfolio piece because the next commits fix real problems,
not because it looks finished.

## License

MIT
