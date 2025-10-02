import 'package:hive/hive.dart';

part 'packing_item.g.dart';

@HiveType(typeId: 3)
class PackingList extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String destination;

  @HiveField(3)
  String season; // 'spring', 'summer', 'autumn', 'winter'

  @HiveField(4)
  int duration; // in days

  @HiveField(5)
  String tripType; // 'business', 'leisure', 'adventure', 'family'

  @HiveField(6)
  List<PackingItem> items;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  DateTime updatedAt;

  @HiveField(9)
  String? weatherInfo;

  PackingList({
    required this.id,
    required this.title,
    required this.destination,
    required this.season,
    required this.duration,
    required this.tripType,
    this.items = const [],
    required this.createdAt,
    required this.updatedAt,
    this.weatherInfo,
  });

  PackingList copyWith({
    String? id,
    String? title,
    String? destination,
    String? season,
    int? duration,
    String? tripType,
    List<PackingItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? weatherInfo,
  }) {
    return PackingList(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      season: season ?? this.season,
      duration: duration ?? this.duration,
      tripType: tripType ?? this.tripType,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      weatherInfo: weatherInfo ?? this.weatherInfo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'season': season,
      'duration': duration,
      'tripType': tripType,
      'items': items.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'weatherInfo': weatherInfo,
    };
  }

  factory PackingList.fromJson(Map<String, dynamic> json) {
    return PackingList(
      id: json['id'],
      title: json['title'],
      destination: json['destination'],
      season: json['season'],
      duration: json['duration'],
      tripType: json['tripType'],
      items: (json['items'] as List?)
          ?.map((item) => PackingItem.fromJson(item))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      weatherInfo: json['weatherInfo'],
    );
  }
}

@HiveType(typeId: 4)
class PackingItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String category; // 'clothing', 'electronics', 'toiletries', 'documents', 'accessories', 'other'

  @HiveField(3)
  int quantity;

  @HiveField(4)
  bool isPacked;

  @HiveField(5)
  bool isEssential; // Whether this item is essential for the trip

  @HiveField(6)
  String? notes;

  @HiveField(7)
  String? icon; // Icon name for UI display

  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.quantity = 1,
    this.isPacked = false,
    this.isEssential = false,
    this.notes,
    this.icon,
  });

  PackingItem copyWith({
    String? id,
    String? name,
    String? category,
    int? quantity,
    bool? isPacked,
    bool? isEssential,
    String? notes,
    String? icon,
  }) {
    return PackingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      isPacked: isPacked ?? this.isPacked,
      isEssential: isEssential ?? this.isEssential,
      notes: notes ?? this.notes,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'quantity': quantity,
      'isPacked': isPacked,
      'isEssential': isEssential,
      'notes': notes,
      'icon': icon,
    };
  }

  factory PackingItem.fromJson(Map<String, dynamic> json) {
    return PackingItem(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      quantity: json['quantity'] ?? 1,
      isPacked: json['isPacked'] ?? false,
      isEssential: json['isEssential'] ?? false,
      notes: json['notes'],
      icon: json['icon'],
    );
  }
}
