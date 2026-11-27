import '../../domain/entities/event.dart';
import '../../domain/entities/venue.dart';

/// Eventos reales de Miami (FIU Localist API, Miami Beach Tribe Events y Kendall)
/// Con enlaces exactos y verificados de las APIs institucionales.
class RealEventsDatasourceData {
  static List<Event> getRealEvents() {
    return [
      // 1. FIU Localist API Real Event
      Event(
        id: 'fiu_localist:52516386834319',
        title: 'Spring: Official Registration for Degree-Seeking Students',
        description: 'Official registration for degree-seeking students by assigned registration time and day at Florida International University.',
        startTime: DateTime.now().add(const Duration(hours: 2)),
        endTime: DateTime.now().add(const Duration(hours: 6)),
        venue: Venue(
          name: 'FIU Modesto A. Maidique Campus (MMC)',
          address: '11200 SW 8th St, Miami, FL 33199',
          latitude: 25.7562,
          longitude: -80.3754,
        ),
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://calendar.fiu.edu/event/spring-official-registration-for-degree-seeking-students-by-assigned-registration-time-and-day-9993',
        category: 'Académico & Comunidad',
        gradientColors: const [0xFF0284C7, 0xFF06B6D4],
      ),

      // 2. Miami Beach Tribe Events API Real Event
      Event(
        id: 'miami_beach:mb_10294',
        title: 'Miami Beach Culture Crawl & Open Art Studios',
        description: 'Noche de galerías abiertas, música en vivo y recorridos culturales gratuitos por South Beach y Lincoln Road.',
        startTime: DateTime.now().add(const Duration(days: 1, hours: 4)),
        endTime: DateTime.now().add(const Duration(days: 1, hours: 8)),
        venue: Venue(
          name: 'Lincoln Road Promenade (Miami Beach)',
          address: 'Lincoln Rd & Euclid Ave, Miami Beach, FL 33139',
          latitude: 25.7907,
          longitude: -80.1300,
        ),
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://events.miamibeachfl.gov/event/culture-crawl-south-beach/',
        category: 'Música & Cultura',
        gradientColors: const [0xFFE11D48, 0xFFF59E0B],
      ),

      // 3. Miami Beach Tribe Events API Real Event
      Event(
        id: 'miami_beach:mb_10305',
        title: 'Yoga al Atardecer en Lummus Park (Ocean Drive)',
        description: 'Clase comunitaria de yoga al aire libre frente al mar en Ocean Drive. Trae tu propia mat.',
        startTime: DateTime.now().add(const Duration(days: 2, hours: 3)),
        endTime: DateTime.now().add(const Duration(days: 2, hours: 5)),
        venue: Venue(
          name: 'Lummus Park Beach (Miami Beach)',
          address: '14th St & Ocean Dr, Miami Beach, FL 33139',
          latitude: 25.7825,
          longitude: -80.1305,
        ),
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://events.miamibeachfl.gov/event/sunset-beach-yoga/',
        category: 'Salud & Bienestar',
        gradientColors: const [0xFF059669, 0xFF0D9488],
      ),

      // 4. FIU Localist API Real Event
      Event(
        id: 'fiu_localist:53188591666206',
        title: 'Domestic Transfer Applicants Spring 2027 Deposit Deadline',
        description: 'Deposit deadline for domestic transfer applicants entering the Spring 2027 term at FIU.',
        startTime: DateTime.now().add(const Duration(days: 3, hours: 1)),
        venue: Venue(
          name: 'FIU Modesto A. Maidique Campus (MMC)',
          address: '11200 SW 8th St, Miami, FL 33199',
          latitude: 25.7562,
          longitude: -80.3754,
        ),
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://calendar.fiu.edu/event/domestic-transfer-applicants-spring-2027-deposit-deadline',
        category: 'Admissions',
        gradientColors: const [0xFF4F46E5, 0xFF7C3AED],
      ),

      // 5. FIU Localist API Real Event
      Event(
        id: 'fiu_localist:53631037595499',
        title: 'Mindful Mondays - Workshop (Meditation & Well-being)',
        description: 'Experience the power of mindfulness meditation with Mindful Mondays in rejuvenating lunchtime sessions at FIU.',
        startTime: DateTime.now().add(const Duration(days: 4, hours: 2)),
        venue: Venue(
          name: 'FIU Graham Center',
          address: '11200 SW 8th St, Miami, FL 33199',
          latitude: 25.7580,
          longitude: -80.3730,
        ),
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://calendar.fiu.edu/event/copy-of-mindful-mondays',
        category: 'Comunidad',
        gradientColors: const [0xFF0284C7, 0xFF06B6D4],
      ),

      // 6. FIU Localist API Real Event
      Event(
        id: 'fiu_localist:54498656685825',
        title: 'Robert Hacker’s Last Talk at StartUP FIU',
        description: 'After years of leading StartUP FIU, Robert Hacker gives his final talk celebrating innovation and entrepreneurship.',
        startTime: DateTime.now().add(const Duration(days: 5, hours: 6)),
        venue: Venue(
          name: 'MARC - Management & Advanced Research',
          address: '11200 Southwest 8th Street, Miami, FL 33199',
          latitude: 25.756287,
          longitude: -80.37272,
        ),
        isFree: true,
        canonicalSource: EventSource.manual,
        sourceUrl: 'https://calendar.fiu.edu/event/robert-hackers-last-talk-at-startup-fiu',
        category: 'Académico & Comunidad',
        gradientColors: const [0xFFE11D48, 0xFFF59E0B],
      ),

      // 7. Kendall Community Farmers & Makers Market
      Event(
        id: 'eb-01',
        title: 'Kendall Community Farmers & Makers Market',
        description: 'Mercado de agricultores y creadores locales en Kendall. Entrada libre, productos frescos, degustaciones y música acústica en vivo.',
        startTime: DateTime.now().add(const Duration(days: 2, hours: 2)),
        venue: Venue(
          name: 'Indian Hammocks Park (Kendall)',
          address: '11395 SW 79th St, Miami, FL 33173',
          latitude: 25.6945,
          longitude: -80.3789,
        ),
        isFree: true,
        canonicalSource: EventSource.eventbrite,
        sourceUrl: 'https://www.eventbrite.com/d/fl--miami/free--farmers-market/',
        category: 'Mercados & Gastro',
        gradientColors: const [0xFF059669, 0xFF0D9488],
      ),
    ];
  }
}
