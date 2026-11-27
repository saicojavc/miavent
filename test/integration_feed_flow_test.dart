import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/core/data/repositories/events_repository_impl.dart';
import 'package:miavent/core/network/datasources/public_api_events_datasource.dart';
import 'package:miavent/features/events/presentation/controllers/events_controller.dart';
import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void main() {
  group('Miavent End-to-End Integration Flow Tests', () {
    test('Repository -> Controller -> Feed Filtering -> Subscription Integration', () async {
      TestWidgetsFlutterBinding.ensureInitialized();

      // 1. Inicializar repositorio con datasource público directo
      final repository = EventsRepositoryImpl(
        apiDatasource: PublicApiEventsDatasource(),
      );

      // 2. Inicializar controlador de eventos
      final controller = EventsController(repository: repository);
      expect(controller.state, equals(EventsFeedState.initial));

      // 3. Cargar eventos
      await controller.loadEvents();
      expect(controller.state, equals(EventsFeedState.success));
      expect(controller.events.isNotEmpty, isTrue);

      // 4. Búsqueda por texto en tiempo real
      controller.setSearchQuery('Miami Beach');
      expect(controller.searchQuery, equals('Miami Beach'));

      // 5. Probar suscripción al boletín con zonas preferidas
      controller.setSearchQuery('');
      final subController = SubscriptionController();

      final subResult = await subController.subscribe('estudiante@fiu.edu');
      expect(subResult, isTrue);
      expect(subController.state, equals(SubscriptionState.success));
      expect(subController.currentSubscription?.email, equals('estudiante@fiu.edu'));
      expect(subController.currentSubscription?.preferredZones, contains('FIU / University Park'));
      expect(subController.currentSubscription?.preferredZones, contains('Kendall / West Kendall'));
    });
  });
}
