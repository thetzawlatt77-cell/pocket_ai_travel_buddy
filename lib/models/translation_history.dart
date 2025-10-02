import 'package:hive/hive.dart';

part 'translation_history.g.dart';

@HiveType(typeId: 2)
class TranslationHistory extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String originalText;

  @HiveField(2)
  String translatedText;

  @HiveField(3)
  String sourceLanguage;

  @HiveField(4)
  String targetLanguage;

  @HiveField(5)
  String? culturalNote;

  @HiveField(6)
  String? imagePath; // Path to the image if translated from image

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  bool isFavorite;

  @HiveField(9)
  String? category; // 'menu', 'sign', 'ad', 'general'

  TranslationHistory({
    required this.id,
    required this.originalText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.culturalNote,
    this.imagePath,
    required this.createdAt,
    this.isFavorite = false,
    this.category,
  });

  TranslationHistory copyWith({
    String? id,
    String? originalText,
    String? translatedText,
    String? sourceLanguage,
    String? targetLanguage,
    String? culturalNote,
    String? imagePath,
    DateTime? createdAt,
    bool? isFavorite,
    String? category,
  }) {
    return TranslationHistory(
      id: id ?? this.id,
      originalText: originalText ?? this.originalText,
      translatedText: translatedText ?? this.translatedText,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      culturalNote: culturalNote ?? this.culturalNote,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalText': originalText,
      'translatedText': translatedText,
      'sourceLanguage': sourceLanguage,
      'targetLanguage': targetLanguage,
      'culturalNote': culturalNote,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
      'category': category,
    };
  }

  factory TranslationHistory.fromJson(Map<String, dynamic> json) {
    return TranslationHistory(
      id: json['id'],
      originalText: json['originalText'],
      translatedText: json['translatedText'],
      sourceLanguage: json['sourceLanguage'],
      targetLanguage: json['targetLanguage'],
      culturalNote: json['culturalNote'],
      imagePath: json['imagePath'],
      createdAt: DateTime.parse(json['createdAt']),
      isFavorite: json['isFavorite'] ?? false,
      category: json['category'],
    );
  }
}
