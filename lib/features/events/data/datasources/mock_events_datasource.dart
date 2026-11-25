import '../../domain/entities/event.dart';
import '../../domain/entities/venue.dart';

/// Datos de prueba realistas para Miami (Kendall, Brickell, Coral Gables, Wynwood)
/// Con estética visual moderna, categorías y banners gradientes temáticos.
class MockEventsDatasource {
  static List<Event> getRawScrapedEvents() {
    final now = DateTime.now();

    // Venue 1: Kendall Indian Hammocks Park
    final venueKendall = Venue(
      name: 'Indian Hammocks Park (Kendall)',
      address: '11395 SW 79th St, Miami, FL 33173',
      latitude: 25.6945,
      longitude: -80.3789,
    );

    // Venue 2: FIU Engineering Center (107th Ave)
    final venueFIU = Venue(
      name: 'FIU Engineering Center - Room 1100',
      address: '10555 W Flagler St, Miami, FL 33174',
      latitude: 25.7681,
      longitude: -80.3683,
    );

    // Venue 3: The LAB Miami (Wynwood)
    final venueWynwood = Venue(
      name: 'The LAB Miami Coworking',
      address: '400 NW 26th St, Miami, FL 33127',
      latitude: 25.8016,
      longitude: -80.2012,
    );

    // Venue 4: Brickell City Centre
    final venueBrickell = Venue(
      name: 'Brickell City Centre Plaza',
      address: '701 S Miami Ave, Miami, FL 33130',
      latitude: 25.7668,
      longitude: -80.1931,
    );

    return [
      // 1. EVENTBRITE: Feria comunitaria en Kendall
      Event(
        id: 'eb-01',
        title: 'Kendall Community Farmers & Makers Market',
        description: 'Mercado de agricultores y creadores locales en Kendall. Entrada libre, productos frescos, degustaciones y música acústica en vivo.',
        startTime: now.add(const Duration(days: 1, hours: 2)),
        endTime: now.add(const Duration(days: 1, hours: 6)),
        venue: venueKendall,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl:
            'https://eventbrite.com/e/kendall-farmers-market-free-admission',
        category: 'Mercados & Gastro',
        gradientColors: const [0xFF059669, 0xFF0D9488], // Emerald -> Teal
      ),

      // 2. LUMA: El MISMO evento en Kendall pero publicado en Luma (¡Duplicado!)
      Event(
        id: 'lu-01',
        title: 'Kendall Community Farmers and Makers Market - Free Admission',
        description: 'Join us for Kendall Community Market this weekend with food trucks and local artisans.',
        startTime: now.add(const Duration(days: 1, hours: 2, minutes: 15)),
        venue: venueKendall,
        isFree: true,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/kendall-makers-market',
        category: 'Mercados & Gastro',
        gradientColors: const [0xFF059669, 0xFF0D9488],
      ),

      // 3. EVENTBRITE: Taller de Python en FIU
      Event(
        id: 'eb-02',
        title: 'Python Miami Devs: Construyendo con LLMs Locales',
        description: 'Charla técnica y taller práctico sobre despliegue de modelos de lenguaje en hardware local, agentes y pipelines autónomos.',
        startTime: now.add(const Duration(days: 2, hours: 4)),
        venue: venueFIU,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://eventbrite.com/e/python-miami-llms-fiu',
        category: 'Tecnología & IA',
        gradientColors: const [0xFF4F46E5, 0xFF7C3AED], // Indigo -> Violet
      ),

      // 4. MEETUP: El MISMO taller de Python en FIU publicado en Meetup (¡Duplicado!)
      Event(
        id: 'mu-01',
        title: 'Python Miami Developers: Construyendo con LLMs Locales en FIU',
        description:
            'Taller mensual del grupo de Python en el FIU Engineering Center.',
        startTime: now.add(const Duration(days: 2, hours: 4)),
        venue: venueFIU,
        isFree: true,
        canonicalSource: EventSource.meetup,
        sourceUrl: 'https://meetup.com/python-miami/events/2991029',
        category: 'Tecnología & IA',
        gradientColors: const [0xFF4F46E5, 0xFF7C3AED],
      ),

      // 5. LUMA: Happy Hour de Fundadores en Wynwood
      Event(
        id: 'lu-02',
        title: 'Wynwood Tech Founders & Builders Mixer',
        description: 'Encuentro relajado para desarrolladores, diseñadores y creadores de software en The LAB Miami. Cervezas artesanales de cortesía.',
        startTime: now.add(const Duration(days: 3, hours: 6)),
        venue: venueWynwood,
        isFree: true,
        canonicalSource: EventSource.luma,
        sourceUrl: 'https://lu.ma/wynwood-builders-mixer',
        category: 'Startups & Redes',
        gradientColors: const [0xFF0284C7, 0xFF06B6D4], // Sky Blue -> Cyan
      ),

      // 6. EVENTBRITE: Noche de Arte y Jazz en Brickell
      Event(
        id: 'eb-03',
        title: 'Brickell Jazz & Art Under the Stars',
        description: 'Concierto de jazz en vivo al aire libre en la plaza central de Brickell. Asientos por orden de llegada y expo de artistas emergentes.',
        startTime: now.add(const Duration(days: 4, hours: 7)),
        venue: venueBrickell,
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://eventbrite.com/e/brickell-jazz-under-stars',
        category: 'Música & Cultura',
        gradientColors: const [0xFFE11D48, 0xFFF59E0B], // Rose -> Amber Sunset
      ),

      // 7. EVENTO DE PAGO (para verificar el filtro de solo gratis)
      Event(
        id: 'eb-04',
        title: 'Conferencia de Inversión Inmobiliaria Miami 2026',
        description: 'Seminario profesional con paneles de expertos y networking corporativo.',
        startTime: now.add(const Duration(days: 5, hours: 1)),
        venue: venueBrickell,
        isFree: false,
        priceUsd: 149.0,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://eventbrite.com/e/miami-real-estate-summit-paid',
        category: 'Negocios',
        gradientColors: const [0xFF334155, 0xFF1E293B],
      ),
    ];
  }
}
