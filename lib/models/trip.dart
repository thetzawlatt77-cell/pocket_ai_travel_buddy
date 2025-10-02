import 'package:hive/hive.dart';

part 'trip.g.dart';

@HiveType(typeId: 0)
class Trip extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String destination;

  @HiveField(3)
  int duration; // in days

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime endDate;

  @HiveField(6)
  List<ItineraryItem> itinerary;

  @HiveField(7)
  String? notes;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  DateTime updatedAt;

  Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.duration,
    required this.startDate,
    required this.endDate,
    this.itinerary = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Trip copyWith({
    String? id,
    String? title,
    String? destination,
    int? duration,
    DateTime? startDate,
    DateTime? endDate,
    List<ItineraryItem>? itinerary,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      duration: duration ?? this.duration,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      itinerary: itinerary ?? this.itinerary,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'destination': destination,
      'duration': duration,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'itinerary': itinerary.map((item) => item.toJson()).toList(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'],
      title: json['title'],
      destination: json['destination'],
      duration: json['duration'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      itinerary: (json['itinerary'] as List?)
          ?.map((item) => ItineraryItem.fromJson(item))
          .toList() ?? [],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

@HiveType(typeId: 1)
class ItineraryItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String type; // 'landmark', 'restaurant', 'activity', 'transport'

  @HiveField(4)
  String? location;

  @HiveField(5)
  DateTime? startTime;

  @HiveField(6)
  DateTime? endTime;

  @HiveField(7)
  double? rating;

  @HiveField(8)
  String? imageUrl;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  bool isCompleted;

  ItineraryItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.location,
    this.startTime,
    this.endTime,
    this.rating,
    this.imageUrl,
    this.notes,
    this.isCompleted = false,
  });

  ItineraryItem copyWith({
    String? id,
    String? title,
    String? description,
    String? type,
    String? location,
    DateTime? startTime,
    DateTime? endTime,
    double? rating,
    String? imageUrl,
    String? notes,
    bool? isCompleted,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      location: location ?? this.location,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type,
      'location': location,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'rating': rating,
      'imageUrl': imageUrl,
      'notes': notes,
      'isCompleted': isCompleted,
    };
  }

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    return ItineraryItem(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: json['type'],
      location: json['location'],
      startTime: json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      rating: json['rating']?.toDouble(),
      imageUrl: json['imageUrl'],
      notes: json['notes'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}
