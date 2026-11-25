import 'package:miavent/features/subscription/presentation/controllers/subscription_controller.dart';

void _assert(bool condition, String message) {
  if (!condition) {
    throw Exception('FAILED: $message');
  }
}

Future<void> main() async {
  print('[SubscriptionController Test] Iniciando pruebas de suscripción al boletín...');

  final controller = SubscriptionController();

  // 1. Validaciones de correo electrónico
  _assert(SubscriptionController.isValidEmail('usuario@miami.com'), 'Email válido debe retornar true');
  _assert(SubscriptionController.isValidEmail('kendall.dev@fiu.edu'), 'Email FIU debe retornar true');
  _assert(!SubscriptionController.isValidEmail('email-invalido'), 'Email inválido debe retornar false');
  _assert(!SubscriptionController.isValidEmail(''), 'Email vacío debe retornar false');
  print('  [PASS] Validación estricta de formato de correo');

  // 2. Selección de zonas
  _assert(controller.selectedZones.contains('Kendall'), 'Kendall debe estar seleccionada por defecto');
  controller.toggleZone('Wynwood');
  _assert(controller.selectedZones.contains('Wynwood'), 'Wynwood debe añadirse a las zonas');
  print('  [PASS] Alternancia de zonas de interés');

  // 3. Flujo de Suscripción con Error
  bool errorSuccess = await controller.subscribe('correo-malo');
  _assert(!errorSuccess, 'Suscripción con correo inválido debe fallar');
  _assert(controller.state == SubscriptionState.error, 'Estado debe ser error');
  _assert(controller.errorMessage != null, 'Mensaje de error debe estar presente');
  print('  [PASS] Manejo de errores de validación');

  // 4. Flujo de Suscripción Exitoso
  bool success = await controller.subscribe('hola@miavent.miami');
  _assert(success, 'Suscripción con correo válido debe ser exitosa');
  _assert(controller.state == SubscriptionState.success, 'Estado debe ser success');
  _assert(controller.currentSubscription != null, 'Entidad de suscripción debe crearse');
  _assert(controller.currentSubscription!.email == 'hola@miavent.miami', 'Email suscrito debe coincidir');
  print('  [PASS] Registro exitoso de suscripción');

  print('[SubscriptionController Test] Pruebas pasaron con éxito (0 fallos).');
}
