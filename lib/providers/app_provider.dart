import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/translation_history.dart';
import '../models/packing_item.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  // Current selected tab index
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  // Trip data
  List<Trip> _trips = [];
  List<Trip> get trips => _trips;

  // Translation history
  List<TranslationHistory> _translationHistory = [];
  List<TranslationHistory> get translationHistory => _translationHistory;

  // Packing lists
  List<PackingList> _packingLists = [];
  List<PackingList> get packingLists => _packingLists;

  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Error message
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void setCurrentTab(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Load data from storage
  Future<void> loadData() async {
    try {
      setLoading(true);
      _trips = await StorageService().getAllTrips();
      _translationHistory = await StorageService().getAllTranslations();
      _packingLists = await StorageService().getAllPackingLists();
      notifyListeners();
    } catch (e) {
      setError('Failed to load data: $e');
    } finally {
      setLoading(false);
    }
  }

  // Trip management
  Future<void> addTrip(Trip trip) async {
    await StorageService().saveTrip(trip);
    _trips.add(trip);
    notifyListeners();
  }

  Future<void> updateTrip(Trip trip) async {
    await StorageService().updateTrip(trip);
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index != -1) {
      _trips[index] = trip;
      notifyListeners();
    }
  }

  Future<void> deleteTrip(String tripId) async {
    await StorageService().deleteTrip(tripId);
    _trips.removeWhere((trip) => trip.id == tripId);
    notifyListeners();
  }

  // Translation history management
  Future<void> addTranslation(TranslationHistory translation) async {
    await StorageService().saveTranslation(translation);
    _translationHistory.insert(0, translation); // Add to beginning
    if (_translationHistory.length > 100) { // Keep only last 100 translations
      _translationHistory = _translationHistory.take(100).toList();
    }
    notifyListeners();
  }

  Future<void> clearTranslationHistory() async {
    await StorageService().clearAllTranslations();
    _translationHistory.clear();
    notifyListeners();
  }

  // Packing list management
  Future<void> addPackingList(PackingList packingList) async {
    await StorageService().savePackingList(packingList);
    _packingLists.add(packingList);
    notifyListeners();
  }

  Future<void> updatePackingList(PackingList packingList) async {
    await StorageService().updatePackingList(packingList);
    final index = _packingLists.indexWhere((p) => p.id == packingList.id);
    if (index != -1) {
      _packingLists[index] = packingList;
      notifyListeners();
    }
  }

  Future<void> deletePackingList(String packingListId) async {
    await StorageService().deletePackingList(packingListId);
    _packingLists.removeWhere((list) => list.id == packingListId);
    notifyListeners();
  }

  // Search functionality
  List<Trip> searchTrips(String query) {
    if (query.isEmpty) return _trips;
    return _trips.where((trip) =>
        trip.destination.toLowerCase().contains(query.toLowerCase()) ||
        trip.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  List<TranslationHistory> searchTranslations(String query) {
    if (query.isEmpty) return _translationHistory;
    return _translationHistory.where((translation) =>
        translation.originalText.toLowerCase().contains(query.toLowerCase()) ||
        translation.translatedText.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}
