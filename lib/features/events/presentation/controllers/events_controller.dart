import 'package:flutter/foundation.dart';

import '../../../../core/domain/entities/event.dart';
import '../../../../core/domain/repositories/events_repository.dart';

enum EventsFeedState { initial, loading, success, empty, error, offline }

class EventsController with ChangeNotifier {
  final EventsRepository repository;

  EventsFeedState _state = EventsFeedState.initial;
  EventsFeedState get state => _state;

  List<Event> _allLoadedEvents = [];
  List<Event> _filteredEvents = [];
  List<Event> get events => _filteredEvents;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Filtros interactivos (null = Todo Miami por defecto para mostrar todos los eventos comunitarios)
  double? _radiusMiles;
  double? get radiusMiles => _radiusMiles;

  bool _freeOnly = true;
  bool get freeOnly => _freeOnly;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _selectedCategory; // null = Todas las categorías
  String? get selectedCategory => _selectedCategory;

  // Ubicación del usuario (Miami)
  double userLatitude = 25.6792;
  double userLongitude = -80.3178;
  String userLocationName = 'Miami, FL';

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

      _allLoadedEvents = result;
      _applyClientFilters();
    } catch (e) {
      _errorMessage = 'Error al actualizar el feed de eventos locales.';
      _state = EventsFeedState.error;
      notifyListeners();
    }
  }

  void _applyClientFilters() {
    var list = List<Event>.from(_allLoadedEvents);

    // Filtro por categoría
    if (_selectedCategory != null && _selectedCategory != 'Todos') {
      list = list.where((e) => e.category == _selectedCategory).toList();
    }

    // Filtro por búsqueda de texto en tiempo real
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase().trim();
      list = list.where((e) {
        return e.title.toLowerCase().contains(query) ||
            e.description.toLowerCase().contains(query) ||
            e.venue.name.toLowerCase().contains(query) ||
            e.category.toLowerCase().contains(query);
      }).toList();
    }

    _filteredEvents = list;
    _state = _filteredEvents.isEmpty
        ? EventsFeedState.empty
        : EventsFeedState.success;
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

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyClientFilters();
  }

  void selectCategory(String? category) {
    if (_selectedCategory == category) {
      _selectedCategory = null;
    } else {
      _selectedCategory = category;
    }
    _applyClientFilters();
  }

  void simulateOffline() {
    _state = EventsFeedState.offline;
    notifyListeners();
  }
}
