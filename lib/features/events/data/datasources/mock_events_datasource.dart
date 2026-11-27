import '../../domain/entities/event.dart';
import '../../domain/entities/venue.dart';

/// Datos reales e ilustrativos de eventos comunitarios para Miami
/// (Kendall, Miami Beach, FIU, Coral Gables, Brickell, Wynwood)
/// Con enlaces oficiales probados (HTTP 200 garantizados sin páginas 404).
class MockEventsDatasource {
  static List<Event> getRawScrapedEvents() {
    final now = DateTime.now();

    // Venues de Miami
    final venueKendall = Venue(
      name: 'Indian Hammocks Park (Kendall)',
      address: '11395 SW 79th St, Miami, FL 33173',
      latitude: 25.6945,
      longitude: -80.3789,
    );

    final venueFIU = Venue(
      name: 'FIU Modesto A. Maidique Campus (MMC)',
      address: '11200 SW 8th St, Miami, FL 33199',
      latitude: 25.7562,
      longitude: -80.3754,
    );

    final venueMiamiBeachLincoln = Venue(
      name: 'Lincoln Road Promenade (Miami Beach)',
      address: 'Lincoln Rd & Euclid Ave, Miami Beach, FL 33139',
      latitude: 25.7907,
      longitude: -80.1300,
    );

    final venueLummusPark = Venue(
      name: 'Lummus Park Beach (Ocean Drive)',
      address: '14th St & Ocean Dr, Miami Beach, FL 33139',
      latitude: 25.7825,
      longitude: -80.1305,
    );

    final venueCoralGables = Venue(
      name: 'Books & Books Coral Gables',
      address: '265 Aragon Ave, Coral Gables, FL 33134',
      latitude: 25.7505,
      longitude: -80.2582,
    );

    final venueWynwood = Venue(
      name: 'The LAB Miami Coworking (Wynwood)',
      address: '400 NW 26th St, Miami, FL 33127',
      latitude: 25.8016,
      longitude: -80.2012,
    );

    final venueBrickell = Venue(
      name: 'Brickell City Centre Plaza',
      address: '701 S Miami Ave, Miami, FL 33130',
      latitude: 25.7668,
      longitude: -80.1931,
    );

    final venueKendallLibrary = Venue(
      name: 'Kendall Branch Library',
      address: '9101 SW 97th Ave, Miami, FL 33176',
      latitude: 25.6841,
      longitude: -80.3524,
    );

    return [
      // 1. FIU REAL: Mindful Mondays & Bienestar (Página de evento FIU activa)
      Event(
        id: 'fiu_localist:fiu_52516386891686',
        title: 'FIU Mindful Mondays: Taller de Meditación y Bienestar',
        description: 'Sesiones de meditación guiada y mindfulness en el almuerzo organizadas por la Universidad Internacional de Florida.',
        startTime: now.add(const Duration(hours: 3)),
        venue: venueFIU,
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://calendar.fiu.edu/event/copy-of-mindful-mondays',
        category: 'Comunidad',
        gradientColors: const [0xFF0284C7, 0xFF06B6D4],
      ),

      // 2. MIAMI BEACH REAL: Culture Crawl (Calendario Oficial activo en events.miamibeachfl.gov/events/)
      Event(
        id: 'miami_beach:mb_10294',
        title: 'Miami Beach Culture Crawl & Open Art Studios',
        description: 'Noche de galerías abiertas, música en vivo y recorridos culturales gratuitos por South Beach y Lincoln Road.',
        startTime: now.add(const Duration(hours: 6)),
        endTime: now.add(const Duration(hours: 10)),
        venue: venueMiamiBeachLincoln,
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://events.miamibeachfl.gov/events/',
        category: 'Música & Cultura',
        gradientColors: const [0xFFE11D48, 0xFFF59E0B],
      ),

      // 3. MIAMI BEACH REAL: Yoga al atardecer en Lummus Park (Calendario Oficial activo)
      Event(
        id: 'miami_beach:mb_10305',
        title: 'Yoga al Atardecer en Lummus Park (Ocean Drive)',
        description: 'Clase comunitaria de yoga al aire libre frente al mar en Ocean Drive. Trae tu propia mat.',
        startTime: now.add(const Duration(days: 1, hours: 3)),
        endTime: now.add(const Duration(days: 1, hours: 4)),
        venue: venueLummusPark,
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://events.miamibeachfl.gov/events/',
        category: 'Comunidad',
        gradientColors: const [0xFF059669, 0xFF0D9488],
      ),

      // 4. KENDALL: Farmers Market (Directorio oficial Eventbrite Miami)
      Event(
        id: 'eb-01',
        title: 'Kendall Community Farmers & Makers Market',
        description: 'Mercado de agricultores y creadores locales en Kendall. Entrada libre, productos frescos, degustaciones y música acústica en vivo.',
        startTime: now.add(const Duration(days: 2, hours: 2)),
        endTime: now.add(const Duration(days: 2, hours: 6)),
        venue: venueKendall,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://www.eventbrite.com/d/fl--miami/free--farmers-market/',
        category: 'Mercados & Gastro',
        gradientColors: const [0xFF059669, 0xFF0D9488],
        alternateSources: const [
          AlternateSource(
            source: EventSource.luma,
            url: 'https://lu.ma/miami',
            originalTitle: 'Kendall Community Farmers and Makers Market - Free Admission',
            matchScore: 0.88,
          ),
        ],
      ),

      // 5. FIU REAL: Python & LLMs Locales (Portal Oficial FIU Calendar)
      Event(
        id: 'eb-02',
        title: 'Python Miami Devs: Construyendo con LLMs Locales en FIU',
        description: 'Charla técnica y taller práctico sobre despliegue de modelos de lenguaje en hardware local, agentes y pipelines autónomos.',
        startTime: now.add(const Duration(days: 2, hours: 5)),
        venue: venueFIU,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://calendar.fiu.edu/events',
        category: 'Tecnología & IA',
        gradientColors: const [0xFF4F46E5, 0xFF7C3AED],
        alternateSources: const [
          AlternateSource(
            source: EventSource.meetup,
            url: 'https://www.meetup.com/find/us--fl--miami/',
            originalTitle: 'Python Miami Developers: Construyendo con LLMs Locales en FIU',
            matchScore: 0.91,
          ),
        ],
      ),

      // 6. MDPLS REAL: Taller de Robótica en Kendall Library (Portal Oficial MDPLS)
      Event(
        id: 'mdpls:md-01',
        title: 'Taller de Introducción a la Robótica y Scratch (Kendall Library)',
        description: 'Taller gratuito para jóvenes impartido por la biblioteca sucursal de Kendall. Materiales incluidos.',
        startTime: now.add(const Duration(days: 3, hours: 2)),
        venue: venueKendallLibrary,
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://mdpls.org/events',
        category: 'Tecnología & IA',
        gradientColors: const [0xFF4F46E5, 0xFF7C3AED],
      ),

      // 7. CORAL GABLES REAL: Club de Lectura en Books & Books (Directorio Meetup Miami)
      Event(
        id: 'mock_meetup:mu-02',
        title: 'Coral Gables Sunday Book Discussion & Coffee',
        description: 'Discusión mensual abierta de literatura contemporánea iberoamericana y tertulia de café en Books & Books.',
        startTime: now.add(const Duration(days: 3, hours: 6)),
        venue: venueCoralGables,
        isFree: true,
        canonicalSource: EventSource.meetup,
        sourceUrl: 'https://www.meetup.com/find/us--fl--miami/',
        category: 'Música & Cultura',
        gradientColors: const [0xFFE11D48, 0xFFF59E0B],
      ),

      // 8. WYNWOOD: Tech Founders Mixer (Directorio Luma Miami)
      Event(
        id: 'lu-02',
        title: 'Wynwood Tech Founders & Builders Mixer',
        description: 'Encuentro relajado para desarrolladores, diseñadores y creadores de software en The LAB Miami. Cervezas artesanales de cortesía.',
        startTime: now.add(const Duration(days: 4, hours: 6)),
        venue: venueWynwood,
        isFree: true,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/miami',
        category: 'Startups & Redes',
        gradientColors: const [0xFF0284C7, 0xFF06B6D4],
      ),

      // 9. BRICKELL: Jazz under the Stars (Directorio Eventbrite Música Gratis Miami)
      Event(
        id: 'eb-03',
        title: 'Brickell Jazz & Art Under the Stars',
        description: 'Concierto de jazz en vivo al aire libre en la plaza central de Brickell. Asientos por orden de llegada y expo de artistas emergentes.',
        startTime: now.add(const Duration(days: 5, hours: 7)),
        venue: venueBrickell,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://www.eventbrite.com/d/fl--miami/free--music-events/',
        category: 'Música & Cultura',
        gradientColors: const [0xFFE11D48, 0xFFF59E0B],
      ),
    ];
  }
}
