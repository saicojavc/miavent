import 'package:flutter_test/flutter_test.dart';
import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void main() {
  group('SubscriptionController Tests', () {
    test('Email validations work correctly', () {
      expect(SubscriptionController.isValidEmail('usuario@miami.com'), isTrue);
      expect(SubscriptionController.isValidEmail('kendall.dev@fiu.edu'), isTrue);
      expect(SubscriptionController.isValidEmail('email-invalido'), isFalse);
      expect(SubscriptionController.isValidEmail(''), isFalse);
    });

    test('Zone selection toggle works', () {
      final controller = SubscriptionController();
      expect(controller.selectedZones.contains('Kendall'), isTrue);
      controller.toggleZone('Wynwood');
      expect(controller.selectedZones.contains('Wynwood'), isTrue);
    });

    test('Subscription flow handles invalid email with error state', () async {
      final controller = SubscriptionController();
      final errorSuccess = await controller.subscribe('correo-malo');
      expect(errorSuccess, isFalse);
      expect(controller.state, equals(SubscriptionState.error));
      expect(controller.errorMessage, isNotNull);
    });

    test('Subscription flow succeeds with valid email', () async {
      final controller = SubscriptionController();
      final success = await controller.subscribe('hola@miavent.miami');
      expect(success, isTrue);
      expect(controller.state, equals(SubscriptionState.success));
      expect(controller.currentSubscription, isNotNull);
      expect(controller.currentSubscription!.email, equals('hola@miavent.miami'));
    });
  });
}
