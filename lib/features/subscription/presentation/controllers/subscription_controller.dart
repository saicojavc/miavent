import 'package:flutter/foundation.dart';
import '../../domain/entities/subscription.dart';

enum SubscriptionState { idle, submitting, success, error }

class SubscriptionController with ChangeNotifier {
  SubscriptionState _state = SubscriptionState.idle;
  SubscriptionState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Subscription? _currentSubscription;
  Subscription? get currentSubscription => _currentSubscription;

  final List<String> _selectedZones = ['Kendall', 'FIU'];
  List<String> get selectedZones => List.unmodifiable(_selectedZones);

  final List<String> availableZones = const [
    'Kendall',
    'FIU',
    'Wynwood',
    'Brickell',
    'Coral Gables',
  ];

  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return false;
    final emailRegex = RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(trimmed);
  }

  void toggleZone(String zone) {
    if (_selectedZones.contains(zone)) {
      if (_selectedZones.length > 1) {
        _selectedZones.remove(zone);
      }
    } else {
      _selectedZones.add(zone);
    }
    notifyListeners();
  }

  Future<bool> subscribe(String email) async {
    final trimmedEmail = email.trim();
    if (!isValidEmail(trimmedEmail)) {
      _errorMessage = 'Por favor ingresa un correo electrónico válido.';
      _state = SubscriptionState.error;
      notifyListeners();
      return false;
    }

    _state = SubscriptionState.submitting;
    _errorMessage = null;
    notifyListeners();

    // Simula procesamiento de registro
    await Future.delayed(const Duration(milliseconds: 300));

    _currentSubscription = Subscription(
      email: trimmedEmail,
      preferredZones: List.from(_selectedZones),
      subscribedAt: DateTime.now(),
    );

    _state = SubscriptionState.success;
    notifyListeners();
    return true;
  }

  void reset() {
    _state = SubscriptionState.idle;
    _errorMessage = null;
    notifyListeners();
  }
}
