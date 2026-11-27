import 'package:flutter/foundation.dart';
import '../../../../core/domain/entities/subscription.dart';

enum SubscriptionState { initial, submitting, success, error }

class SubscriptionController with ChangeNotifier {
  SubscriptionState _state = SubscriptionState.initial;
  SubscriptionState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserSubscription? _currentSubscription;
  UserSubscription? get currentSubscription => _currentSubscription;

  final List<String> availableZones = const [
    'FIU / University Park',
    'Kendall / West Kendall',
    'South Beach / Miami Beach',
    'Brickell / Downtown',
    'Wynwood / Edgewater',
  ];

  final Set<String> _selectedZones = {'FIU / University Park', 'Kendall / West Kendall'};
  Set<String> get selectedZones => Set.unmodifiable(_selectedZones);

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
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail.isEmpty || !cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      _errorMessage = 'Por favor, ingresa un correo electrónico válido.';
      _state = SubscriptionState.error;
      notifyListeners();
      return false;
    }

    _state = SubscriptionState.submitting;
    _errorMessage = null;
    notifyListeners();

    // Simula envío a servicio distribuido de boletines
    await Future.delayed(const Duration(milliseconds: 350));

    _currentSubscription = UserSubscription(
      email: cleanEmail,
      preferredZones: _selectedZones.toList(),
      subscribedAt: DateTime.now(),
    );

    _state = SubscriptionState.success;
    notifyListeners();
    return true;
  }

  void reset() {
    _state = SubscriptionState.initial;
    _errorMessage = null;
    notifyListeners();
  }
}
