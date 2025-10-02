import '../models/packing_item.dart';

class PackingListService {
  static final PackingListService _instance = PackingListService._internal();
  factory PackingListService() => _instance;
  PackingListService._internal();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (!_isInitialized) {
      _isInitialized = true;
      // Initialize AI models here
      // In a real implementation, you would load your packing list models
    }
  }

  Future<PackingList> generatePackingList({
    required String destination,
    required int duration,
    required String season,
    required String tripType,
    String? weatherInfo,
  }) async {
    try {
      // TODO: Implement actual AI-powered packing list generation
      // For now, return a mock packing list
      await Future.delayed(const Duration(seconds: 1)); // Simulate AI processing
      
      final items = _generatePackingItems(destination, duration, season, tripType, weatherInfo);
      
      return PackingList(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Packing List for $destination',
        destination: destination,
        season: season,
        duration: duration,
        tripType: tripType,
        items: items,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        weatherInfo: weatherInfo,
      );
    } catch (e) {
      throw Exception('Failed to generate packing list: $e');
    }
  }

  List<PackingItem> _generatePackingItems(
    String destination,
    int duration,
    String season,
    String tripType,
    String? weatherInfo,
  ) {
    final items = <PackingItem>[];
    
    // Essential items for all trips
    items.addAll(_getEssentialItems());
    
    // Season-specific items
    items.addAll(_getSeasonalItems(season));
    
    // Trip type specific items
    items.addAll(_getTripTypeItems(tripType));
    
    // Duration-based quantities
    items.addAll(_getDurationBasedItems(duration));
    
    // Weather-specific items
    if (weatherInfo != null) {
      items.addAll(_getWeatherBasedItems(weatherInfo));
    }
    
    return items;
  }

  List<PackingItem> _getEssentialItems() {
    return [
      PackingItem(
        id: 'passport',
        name: 'Passport',
        category: 'documents',
        isEssential: true,
        icon: 'passport',
        notes: 'Check expiration date',
      ),
      PackingItem(
        id: 'phone',
        name: 'Phone & Charger',
        category: 'electronics',
        isEssential: true,
        icon: 'phone',
      ),
      PackingItem(
        id: 'wallet',
        name: 'Wallet & Money',
        category: 'documents',
        isEssential: true,
        icon: 'wallet',
      ),
      PackingItem(
        id: 'toothbrush',
        name: 'Toothbrush & Toothpaste',
        category: 'toiletries',
        isEssential: true,
        icon: 'toothbrush',
      ),
      PackingItem(
        id: 'underwear',
        name: 'Underwear',
        category: 'clothing',
        quantity: 7,
        isEssential: true,
        icon: 'underwear',
      ),
      PackingItem(
        id: 'socks',
        name: 'Socks',
        category: 'clothing',
        quantity: 7,
        isEssential: true,
        icon: 'socks',
      ),
    ];
  }

  List<PackingItem> _getSeasonalItems(String season) {
    switch (season.toLowerCase()) {
      case 'spring':
        return [
          PackingItem(
            id: 'light_jacket',
            name: 'Light Jacket',
            category: 'clothing',
            isEssential: true,
            icon: 'jacket',
          ),
          PackingItem(
            id: 'umbrella',
            name: 'Umbrella',
            category: 'accessories',
            icon: 'umbrella',
          ),
        ];
      case 'summer':
        return [
          PackingItem(
            id: 'sunscreen',
            name: 'Sunscreen',
            category: 'toiletries',
            isEssential: true,
            icon: 'sunscreen',
          ),
          PackingItem(
            id: 'hat',
            name: 'Sun Hat',
            category: 'accessories',
            isEssential: true,
            icon: 'hat',
          ),
          PackingItem(
            id: 'sunglasses',
            name: 'Sunglasses',
            category: 'accessories',
            isEssential: true,
            icon: 'sunglasses',
          ),
          PackingItem(
            id: 'shorts',
            name: 'Shorts',
            category: 'clothing',
            quantity: 3,
            icon: 'shorts',
          ),
        ];
      case 'autumn':
        return [
          PackingItem(
            id: 'sweater',
            name: 'Sweater',
            category: 'clothing',
            isEssential: true,
            icon: 'sweater',
          ),
          PackingItem(
            id: 'light_jacket',
            name: 'Light Jacket',
            category: 'clothing',
            isEssential: true,
            icon: 'jacket',
          ),
        ];
      case 'winter':
        return [
          PackingItem(
            id: 'winter_coat',
            name: 'Winter Coat',
            category: 'clothing',
            isEssential: true,
            icon: 'winter_coat',
          ),
          PackingItem(
            id: 'gloves',
            name: 'Gloves',
            category: 'accessories',
            isEssential: true,
            icon: 'gloves',
          ),
          PackingItem(
            id: 'scarf',
            name: 'Scarf',
            category: 'accessories',
            isEssential: true,
            icon: 'scarf',
          ),
          PackingItem(
            id: 'warm_socks',
            name: 'Warm Socks',
            category: 'clothing',
            quantity: 5,
            isEssential: true,
            icon: 'socks',
          ),
        ];
      default:
        return [];
    }
  }

  List<PackingItem> _getTripTypeItems(String tripType) {
    switch (tripType.toLowerCase()) {
      case 'business':
        return [
          PackingItem(
            id: 'suit',
            name: 'Business Suit',
            category: 'clothing',
            isEssential: true,
            icon: 'suit',
          ),
          PackingItem(
            id: 'dress_shirt',
            name: 'Dress Shirts',
            category: 'clothing',
            quantity: 3,
            isEssential: true,
            icon: 'shirt',
          ),
          PackingItem(
            id: 'laptop',
            name: 'Laptop',
            category: 'electronics',
            isEssential: true,
            icon: 'laptop',
          ),
          PackingItem(
            id: 'business_cards',
            name: 'Business Cards',
            category: 'documents',
            isEssential: true,
            icon: 'business_card',
          ),
        ];
      case 'adventure':
        return [
          PackingItem(
            id: 'hiking_boots',
            name: 'Hiking Boots',
            category: 'clothing',
            isEssential: true,
            icon: 'hiking_boots',
          ),
          PackingItem(
            id: 'backpack',
            name: 'Backpack',
            category: 'accessories',
            isEssential: true,
            icon: 'backpack',
          ),
          PackingItem(
            id: 'water_bottle',
            name: 'Water Bottle',
            category: 'accessories',
            isEssential: true,
            icon: 'water_bottle',
          ),
          PackingItem(
            id: 'first_aid',
            name: 'First Aid Kit',
            category: 'accessories',
            isEssential: true,
            icon: 'first_aid',
          ),
        ];
      case 'beach':
        return [
          PackingItem(
            id: 'swimsuit',
            name: 'Swimsuit',
            category: 'clothing',
            quantity: 2,
            isEssential: true,
            icon: 'swimsuit',
          ),
          PackingItem(
            id: 'beach_towel',
            name: 'Beach Towel',
            category: 'accessories',
            isEssential: true,
            icon: 'towel',
          ),
          PackingItem(
            id: 'flip_flops',
            name: 'Flip Flops',
            category: 'clothing',
            isEssential: true,
            icon: 'flip_flops',
          ),
        ];
      case 'mountain':
        return [
          PackingItem(
            id: 'hiking_boots',
            name: 'Hiking Boots',
            category: 'clothing',
            isEssential: true,
            icon: 'hiking_boots',
          ),
          PackingItem(
            id: 'warm_layers',
            name: 'Warm Layers',
            category: 'clothing',
            quantity: 3,
            isEssential: true,
            icon: 'sweater',
          ),
          PackingItem(
            id: 'headlamp',
            name: 'Headlamp',
            category: 'accessories',
            isEssential: true,
            icon: 'headlamp',
          ),
        ];
      default:
        return [];
    }
  }

  List<PackingItem> _getDurationBasedItems(int duration) {
    final items = <PackingItem>[];
    
    // Adjust clothing quantities based on duration
    if (duration <= 3) {
      items.add(PackingItem(
        id: 'shirts',
        name: 'T-Shirts',
        category: 'clothing',
        quantity: 3,
        icon: 'shirt',
      ));
    } else if (duration <= 7) {
      items.add(PackingItem(
        id: 'shirts',
        name: 'T-Shirts',
        category: 'clothing',
        quantity: 5,
        icon: 'shirt',
      ));
    } else {
      items.add(PackingItem(
        id: 'shirts',
        name: 'T-Shirts',
        category: 'clothing',
        quantity: 7,
        icon: 'shirt',
      ));
    }
    
    // Add laundry detergent for longer trips
    if (duration > 7) {
      items.add(PackingItem(
        id: 'laundry_detergent',
        name: 'Laundry Detergent',
        category: 'toiletries',
        icon: 'detergent',
      ));
    }
    
    return items;
  }

  List<PackingItem> _getWeatherBasedItems(String weatherInfo) {
    final items = <PackingItem>[];
    final weather = weatherInfo.toLowerCase();
    
    if (weather.contains('rain')) {
      items.add(PackingItem(
        id: 'rain_jacket',
        name: 'Rain Jacket',
        category: 'clothing',
        isEssential: true,
        icon: 'rain_jacket',
      ));
      items.add(PackingItem(
        id: 'umbrella',
        name: 'Umbrella',
        category: 'accessories',
        isEssential: true,
        icon: 'umbrella',
      ));
    }
    
    if (weather.contains('snow')) {
      items.add(PackingItem(
        id: 'winter_boots',
        name: 'Winter Boots',
        category: 'clothing',
        isEssential: true,
        icon: 'winter_boots',
      ));
    }
    
    if (weather.contains('hot') || weather.contains('sunny')) {
      items.add(PackingItem(
        id: 'sunscreen',
        name: 'Sunscreen',
        category: 'toiletries',
        isEssential: true,
        icon: 'sunscreen',
      ));
    }
    
    return items;
  }
}
