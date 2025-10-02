import 'package:hive_flutter/hive_flutter.dart';
import '../models/trip.dart';
import '../models/translation_history.dart';
import '../models/packing_item.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _tripsBoxName = 'trips';
  static const String _translationsBoxName = 'translations';
  static const String _packingListsBoxName = 'packing_lists';

  late Box<Trip> _tripsBox;
  late Box<TranslationHistory> _translationsBox;
  late Box<PackingList> _packingListsBox;

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Register adapters
    Hive.registerAdapter(TripAdapter());
    Hive.registerAdapter(ItineraryItemAdapter());
    Hive.registerAdapter(TranslationHistoryAdapter());
    Hive.registerAdapter(PackingListAdapter());
    Hive.registerAdapter(PackingItemAdapter());

    // Open boxes
    _tripsBox = await Hive.openBox<Trip>(_tripsBoxName);
    _translationsBox = await Hive.openBox<TranslationHistory>(_translationsBoxName);
    _packingListsBox = await Hive.openBox<PackingList>(_packingListsBoxName);

    _isInitialized = true;
  }

  // Trip management
  Future<void> saveTrip(Trip trip) async {
    await _tripsBox.put(trip.id, trip);
  }

  Future<Trip?> getTrip(String id) async {
    return _tripsBox.get(id);
  }

  Future<List<Trip>> getAllTrips() async {
    return _tripsBox.values.toList();
  }

  Future<void> deleteTrip(String id) async {
    await _tripsBox.delete(id);
  }

  Future<void> updateTrip(Trip trip) async {
    await _tripsBox.put(trip.id, trip);
  }

  // Translation history management
  Future<void> saveTranslation(TranslationHistory translation) async {
    await _translationsBox.put(translation.id, translation);
  }

  Future<TranslationHistory?> getTranslation(String id) async {
    return _translationsBox.get(id);
  }

  Future<List<TranslationHistory>> getAllTranslations() async {
    return _translationsBox.values.toList();
  }

  Future<void> deleteTranslation(String id) async {
    await _translationsBox.delete(id);
  }

  Future<void> clearAllTranslations() async {
    await _translationsBox.clear();
  }

  // Packing list management
  Future<void> savePackingList(PackingList packingList) async {
    await _packingListsBox.put(packingList.id, packingList);
  }

  Future<PackingList?> getPackingList(String id) async {
    return _packingListsBox.get(id);
  }

  Future<List<PackingList>> getAllPackingLists() async {
    return _packingListsBox.values.toList();
  }

  Future<void> deletePackingList(String id) async {
    await _packingListsBox.delete(id);
  }

  Future<void> updatePackingList(PackingList packingList) async {
    await _packingListsBox.put(packingList.id, packingList);
  }

  // Search functionality
  Future<List<Trip>> searchTrips(String query) async {
    final allTrips = await getAllTrips();
    if (query.isEmpty) return allTrips;
    
    return allTrips.where((trip) =>
        trip.destination.toLowerCase().contains(query.toLowerCase()) ||
        trip.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<List<TranslationHistory>> searchTranslations(String query) async {
    final allTranslations = await getAllTranslations();
    if (query.isEmpty) return allTranslations;
    
    return allTranslations.where((translation) =>
        translation.originalText.toLowerCase().contains(query.toLowerCase()) ||
        translation.translatedText.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<List<PackingList>> searchPackingLists(String query) async {
    final allPackingLists = await getAllPackingLists();
    if (query.isEmpty) return allPackingLists;
    
    return allPackingLists.where((list) =>
        list.destination.toLowerCase().contains(query.toLowerCase()) ||
        list.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // Statistics
  Future<Map<String, int>> getStatistics() async {
    final trips = await getAllTrips();
    final translations = await getAllTranslations();
    final packingLists = await getAllPackingLists();

    return {
      'trips': trips.length,
      'translations': translations.length,
      'packing_lists': packingLists.length,
    };
  }

  // Backup and restore
  Future<Map<String, dynamic>> exportData() async {
    final trips = await getAllTrips();
    final translations = await getAllTranslations();
    final packingLists = await getAllPackingLists();

    return {
      'trips': trips.map((trip) => trip.toJson()).toList(),
      'translations': translations.map((translation) => translation.toJson()).toList(),
      'packing_lists': packingLists.map((list) => list.toJson()).toList(),
      'exported_at': DateTime.now().toIso8601String(),
    };
  }

  Future<void> importData(Map<String, dynamic> data) async {
    // Clear existing data
    await _tripsBox.clear();
    await _translationsBox.clear();
    await _packingListsBox.clear();

    // Import trips
    if (data['trips'] != null) {
      for (final tripData in data['trips']) {
        final trip = Trip.fromJson(tripData);
        await saveTrip(trip);
      }
    }

    // Import translations
    if (data['translations'] != null) {
      for (final translationData in data['translations']) {
        final translation = TranslationHistory.fromJson(translationData);
        await saveTranslation(translation);
      }
    }

    // Import packing lists
    if (data['packing_lists'] != null) {
      for (final packingListData in data['packing_lists']) {
        final packingList = PackingList.fromJson(packingListData);
        await savePackingList(packingList);
      }
    }
  }

  // Cleanup
  Future<void> clearAllData() async {
    await _tripsBox.clear();
    await _translationsBox.clear();
    await _packingListsBox.clear();
  }

  Future<void> close() async {
    await _tripsBox.close();
    await _translationsBox.close();
    await _packingListsBox.close();
  }
}
