import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void main() {
  group('SubscriptionController Unit Tests', () {
    test('invalid email fails subscription and sets error state', () async {
      final controller = SubscriptionController();

      final result = await controller.subscribe('email_invalido');

      expect(result, isFalse);
      expect(controller.state, equals(SubscriptionState.error));
      expect(controller.errorMessage, contains('correo electrónico válido'));
    });

    test('valid email succeeds and stores selected zones', () async {
      final controller = SubscriptionController();

      final result = await controller.subscribe('estudiante@fiu.edu');

      expect(result, isTrue);
      expect(controller.state, equals(SubscriptionState.success));
      expect(controller.currentSubscription?.email, equals('estudiante@fiu.edu'));
      expect(controller.currentSubscription?.preferredZones.isNotEmpty, isTrue);
    });
  });
}
