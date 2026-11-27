import '../../domain/entities/event.dart';
import 'real_events_datasource_data.dart';

/// Datasource offline que provee eventos reales de Miami
/// (FIU Localist API y Miami Beach Tribe Events) con URLs exactas y verificadas.
class MockEventsDatasource {
  static List<Event> getRawScrapedEvents() {
    return RealEventsDatasourceData.getRealEvents();
  }
}
