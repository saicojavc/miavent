import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/features/events/data/datasources/remote_events_datasource.dart';
import 'package:miavent/features/events/data/repositories/events_repository_impl.dart';
import 'package:miavent/features/events/presentation/controllers/events_controller.dart';
import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void main() {
  group('Miavent End-to-End Integration Flow Tests', () {
    test('Repository -> Controller -> Feed Filtering -> Subscription Integration', () async {
      // 1. Inicializar repositorio con datasource remoto y fallback offline automático
      final repository = EventsRepositoryImpl(
        remoteDatasource: RemoteEventsDatasource(baseUrl: 'http://localhost:8080'),
      );

      // 2. Inicializar controlador de eventos
      final controller = EventsController(repository: repository);
      expect(controller.state, equals(EventsFeedState.initial));

      // 3. Cargar eventos (ejecuta fetch con fallback a RealEventsDatasourceData y deduplicación)
      await controller.loadEvents();
      expect(controller.state, equals(EventsFeedState.success));
      expect(controller.events.isNotEmpty, isTrue);

      // 4. Búsqueda por texto en tiempo real 'Miami Beach'
      controller.setSearchQuery('Miami Beach');
      expect(controller.searchQuery, equals('Miami Beach'));
      expect(controller.events.any((e) => e.title.contains('Miami Beach')), isTrue);

      // 5. Limpiar búsqueda y probar suscripción al boletín con zonas preferidas
      controller.setSearchQuery('');
      final subController = SubscriptionController();

      final subResult = await subController.subscribe('estudiante@fiu.edu');
      expect(subResult, isTrue);
      expect(subController.state, equals(SubscriptionState.success));
      expect(subController.currentSubscription?.email, equals('estudiante@fiu.edu'));
      expect(subController.currentSubscription?.preferredZones, contains('FIU'));
      expect(subController.currentSubscription?.preferredZones, contains('Kendall'));
    });
  });
}
