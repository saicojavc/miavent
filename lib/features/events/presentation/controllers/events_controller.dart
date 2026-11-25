import 'package:flutter/foundation.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/events_repository.dart';

enum EventsFeedState {
  initial,
  loading,
  success,
  empty,
  error,
  offline,
}

class EventsController with ChangeNotifier {
  final EventsRepository repository;

  EventsFeedState _state = EventsFeedState.initial;
  EventsFeedState get state => _state;

  List<Event> _events = [];
  List<Event> get events => _events;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Filtros
  double? _radiusMiles = 5.0; // 5 millas de radio por defecto (foco Kendall)
  double? get radiusMiles => _radiusMiles;

  bool _freeOnly = true;
  bool get freeOnly => _freeOnly;

  // Ubicación del usuario (coordenadas de Kendall, Miami por defecto)
  double userLatitude = 25.6792;
  double userLongitude = -80.3178;
  String userLocationName = 'Kendall, Miami';

  EventsController({required this.repository});

  Future<void> loadEvents() async {
    _state = EventsFeedState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await repository.getEvents(
        userLat: userLatitude,
        userLng: userLongitude,
        radiusMiles: _radiusMiles,
        freeOnly: _freeOnly,
      );

      _events = result;
      _state = _events.isEmpty ? EventsFeedState.empty : EventsFeedState.success;
    } catch (e) {
      _errorMessage = 'Error al actualizar el feed de eventos locales.';
      _state = EventsFeedState.error;
    }

    notifyListeners();
  }

  void setRadius(double? radius) {
    if (_radiusMiles == radius) return;
    _radiusMiles = radius;
    loadEvents();
  }

  void toggleFreeOnly() {
    _freeOnly = !_freeOnly;
    loadEvents();
  }

  void simulateOffline() {
    _state = EventsFeedState.offline;
    notifyListeners();
  }
}
