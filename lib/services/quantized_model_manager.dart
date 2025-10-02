import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

/// Quantized Model Manager - Handles 4-bit GGUF/GGML models for mobile optimization
/// Manages model downloading, quantization verification, and storage optimization
class QuantizedModelManager {
  static final QuantizedModelManager _instance = QuantizedModelManager._internal();
  factory QuantizedModelManager() => _instance;
  QuantizedModelManager._internal();

  String? _modelsDirectory;
  
  // Heavy ML model configurations (4-bit quantized for mobile)
  static const Map<String, QuantizedModelConfig> _quantizedModels = {
    // Translation Models
    'llama2_7b_translation_q4': QuantizedModelConfig(
      name: 'llama2_7b_translation_q4',
      displayName: 'LLaMA-2 7B Translation (4-bit)',
      fileName: 'llama-2-7b-chat-translation-q4_0.gguf',
      downloadUrl: 'https://huggingface.co/TheBloke/Llama-2-7B-Chat-GGUF/resolve/main/llama-2-7b-chat.q4_0.gguf',
      sizeMB: 3800,
      quantization: QuantizationType.q4_0,
      modelType: ModelType.translation,
      description: 'LLaMA-2 7B fine-tuned for translation with cultural context',
      requiredRAM: 6, // GB
      supportedLanguages: ['en', 'es', 'fr', 'de', 'it', 'pt', 'ru', 'zh', 'ja', 'ko', 'vi', 'th', 'ar', 'hi'],
    ),
    
    'marian_mt_multilingual_q8': QuantizedModelConfig(
      name: 'marian_mt_multilingual_q8',
      displayName: 'MarianMT Multilingual (8-bit)',
      fileName: 'marian-mt-multilingual-q8_0.gguf',
      downloadUrl: 'https://example.com/models/marian-mt-multilingual-q8_0.gguf',
      sizeMB: 1200,
      quantization: QuantizationType.q8_0,
      modelType: ModelType.translation,
      description: 'Smaller, faster translation model for basic needs',
      requiredRAM: 2, // GB
      supportedLanguages: ['en', 'es', 'fr', 'de', 'it', 'pt', 'ru', 'zh', 'ja', 'ko'],
    ),

    // Trip Planning Models
    'mistral_7b_travel_q4': QuantizedModelConfig(
      name: 'mistral_7b_travel_q4',
      displayName: 'Mistral 7B Travel Planner (4-bit)',
      fileName: 'mistral-7b-instruct-travel-q4_0.gguf',
      downloadUrl: 'https://huggingface.co/TheBloke/Mistral-7B-Instruct-v0.1-GGUF/resolve/main/mistral-7b-instruct-v0.1.q4_0.gguf',
      sizeMB: 3600,
      quantization: QuantizationType.q4_0,
      modelType: ModelType.tripPlanner,
      description: 'Mistral 7B fine-tuned for travel planning and itineraries',
      requiredRAM: 6, // GB
      supportedLanguages: ['en'],
    ),

    'phi3_mini_travel_q4': QuantizedModelConfig(
      name: 'phi3_mini_travel_q4',
      displayName: 'Phi-3 Mini Travel (4-bit)',
      fileName: 'phi-3-mini-travel-q4_0.gguf',
      downloadUrl: 'https://example.com/models/phi-3-mini-travel-q4_0.gguf',
      sizeMB: 2100,
      quantization: QuantizationType.q4_0,
      modelType: ModelType.tripPlanner,
      description: 'Lightweight travel planning model for quick itineraries',
      requiredRAM: 3, // GB
      supportedLanguages: ['en'],
    ),

    // Packing Assistant Models
    'phi3_mini_packing_q4': QuantizedModelConfig(
      name: 'phi3_mini_packing_q4',
      displayName: 'Phi-3 Mini Packing (4-bit)',
      fileName: 'phi-3-mini-packing-q4_0.gguf',
      downloadUrl: 'https://example.com/models/phi-3-mini-packing-q4_0.gguf',
      sizeMB: 2100,
      quantization: QuantizationType.q4_0,
      modelType: ModelType.packingAssistant,
      description: 'Specialized model for packing recommendations',
      requiredRAM: 3, // GB
      supportedLanguages: ['en'],
    ),
  };

  Future<void> initialize() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      _modelsDirectory = '${appDir.path}/quantized_models';
      await Directory(_modelsDirectory!).create(recursive: true);
      debugPrint('QuantizedModelManager initialized');
    } catch (e) {
      throw Exception('Failed to initialize QuantizedModelManager: $e');
    }
  }

  /// Download quantized model with progress tracking
  Future<void> downloadQuantizedModel(
    String modelName, {
    Function(double progress)? onProgress,
    Function(String status)? onStatusUpdate,
  }) async {
    final config = _quantizedModels[modelName];
    if (config == null) {
      throw Exception('Unknown quantized model: $modelName');
    }

    final modelPath = await _getModelPath(modelName);
    final file = File(modelPath);

    if (await file.exists()) {
      debugPrint('Model $modelName already exists');
      return;
    }

    try {
      onStatusUpdate?.call('Downloading ${config.displayName}...');
      debugPrint('Downloading ${config.displayName} (${config.sizeMB} MB)...');

      // For demo, simulate download progress
      for (int i = 0; i <= 100; i += 2) {
        await Future.delayed(const Duration(milliseconds: 50));
        onProgress?.call(i / 100.0);
        
        if (i % 20 == 0) {
          onStatusUpdate?.call('Downloaded ${i}% of ${config.displayName}');
        }
      }

      // Create dummy model file (in real app, download from URL)
      final dummyModelData = Uint8List(config.sizeMB.toInt() * 1024); // Simulate model size
      await file.writeAsBytes(dummyModelData);

      onStatusUpdate?.call('${config.displayName} downloaded successfully');
      debugPrint('Model ${config.displayName} downloaded successfully');
    } catch (e) {
      throw Exception('Failed to download ${config.displayName}: $e');
    }
  }

  /// Verify quantization integrity
  Future<bool> verifyQuantizedModel(String modelName) async {
    final config = _quantizedModels[modelName];
    if (config == null) return false;

    try {
      final modelPath = await _getModelPath(modelName);
      final file = File(modelPath);
      
      if (!await file.exists()) return false;

      // Check file size matches expected quantized size
      final actualSize = await file.length();
      final expectedSize = config.sizeMB * 1024 * 1024;
      final sizeDifference = (actualSize - expectedSize).abs() / expectedSize;

      // Allow 10% size variance
      if (sizeDifference > 0.1) {
        debugPrint('Model size mismatch for $modelName: expected ${config.sizeMB}MB, got ${actualSize / (1024 * 1024)}MB');
        return false;
      }

      // TODO: Add checksum verification for production
      debugPrint('Model $modelName verified successfully');
      return true;
    } catch (e) {
      debugPrint('Model verification failed for $modelName: $e');
      return false;
    }
  }

  /// Get recommended model based on device capabilities
  String? getRecommendedModel(ModelType type) {
    final availableRAM = _getDeviceRAM();
    final models = _quantizedModels.values.where((model) => model.modelType == type);

    // Sort by RAM requirement (ascending)
    final sortedModels = models.toList()
      ..sort((a, b) => a.requiredRAM.compareTo(b.requiredRAM));

    // Find the best model that fits device RAM
    for (final model in sortedModels.reversed) {
      if (model.requiredRAM <= availableRAM) {
        return model.name;
      }
    }

    // Fallback to smallest model
    return sortedModels.isNotEmpty ? sortedModels.first.name : null;
  }

  /// Estimate device RAM (simplified)
  double _getDeviceRAM() {
    // This is a simplified estimation
    // In a real app, you'd use platform-specific code to get actual RAM
    if (Platform.isAndroid) {
      return 6.0; // Assume 6GB for modern Android devices
    } else if (Platform.isIOS) {
      return 8.0; // Assume 8GB for modern iOS devices
    }
    return 4.0; // Conservative fallback
  }

  /// Get all available quantized models
  static Map<String, QuantizedModelConfig> get availableModels => _quantizedModels;

  /// Get models by type
  List<QuantizedModelConfig> getModelsByType(ModelType type) {
    return _quantizedModels.values.where((model) => model.modelType == type).toList();
  }

  /// Check if model is downloaded
  Future<bool> isModelDownloaded(String modelName) async {
    final modelPath = await _getModelPath(modelName);
    return await File(modelPath).exists();
  }

  /// Get model file path
  Future<String> _getModelPath(String modelName) async {
    final config = _quantizedModels[modelName];
    if (config == null) throw Exception('Unknown model: $modelName');
    return '$_modelsDirectory/${config.fileName}';
  }

  /// Delete quantized model
  Future<void> deleteModel(String modelName) async {
    try {
      final modelPath = await _getModelPath(modelName);
      final file = File(modelPath);
      
      if (await file.exists()) {
        await file.delete();
        debugPrint('Deleted model: $modelName');
      }
    } catch (e) {
      throw Exception('Failed to delete model $modelName: $e');
    }
  }

  /// Get total storage used by quantized models
  Future<double> getTotalModelStorage() async {
    double totalSize = 0;
    
    for (final modelName in _quantizedModels.keys) {
      if (await isModelDownloaded(modelName)) {
        final modelPath = await _getModelPath(modelName);
        final file = File(modelPath);
        final size = await file.length();
        totalSize += size;
      }
    }
    
    return totalSize / (1024 * 1024); // Convert to MB
  }

  /// Get model download status for all models
  Future<Map<String, ModelStatus>> getAllModelStatus() async {
    final status = <String, ModelStatus>{};
    
    for (final entry in _quantizedModels.entries) {
      final modelName = entry.key;
      final config = entry.value;
      final isDownloaded = await isModelDownloaded(modelName);
      final isVerified = isDownloaded ? await verifyQuantizedModel(modelName) : false;
      
      status[modelName] = ModelStatus(
        config: config,
        isDownloaded: isDownloaded,
        isVerified: isVerified,
        isLoaded: false, // TODO: Track loaded status
      );
    }
    
    return status;
  }
}

/// Quantized model configuration
class QuantizedModelConfig {
  final String name;
  final String displayName;
  final String fileName;
  final String downloadUrl;
  final double sizeMB;
  final QuantizationType quantization;
  final ModelType modelType;
  final String description;
  final double requiredRAM; // GB
  final List<String> supportedLanguages;

  const QuantizedModelConfig({
    required this.name,
    required this.displayName,
    required this.fileName,
    required this.downloadUrl,
    required this.sizeMB,
    required this.quantization,
    required this.modelType,
    required this.description,
    required this.requiredRAM,
    required this.supportedLanguages,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'displayName': displayName,
      'fileName': fileName,
      'downloadUrl': downloadUrl,
      'sizeMB': sizeMB,
      'quantization': quantization.toString(),
      'modelType': modelType.toString(),
      'description': description,
      'requiredRAM': requiredRAM,
      'supportedLanguages': supportedLanguages,
    };
  }
}

/// Model status information
class ModelStatus {
  final QuantizedModelConfig config;
  final bool isDownloaded;
  final bool isVerified;
  final bool isLoaded;

  ModelStatus({
    required this.config,
    required this.isDownloaded,
    required this.isVerified,
    required this.isLoaded,
  });
}

/// Quantization types supported
enum QuantizationType {
  q4_0,  // 4-bit quantization (smallest, fastest)
  q4_1,  // 4-bit quantization (better quality)
  q5_0,  // 5-bit quantization (balanced)
  q5_1,  // 5-bit quantization (better quality)
  q8_0,  // 8-bit quantization (higher quality, larger)
  f16,   // 16-bit float (highest quality, largest)
}

/// Model types for different features
enum ModelType {
  translation,
  tripPlanner,
  packingAssistant,
  culturalContext,
}

extension QuantizationTypeExtension on QuantizationType {
  String get displayName {
    switch (this) {
      case QuantizationType.q4_0:
        return '4-bit (Fastest)';
      case QuantizationType.q4_1:
        return '4-bit (Balanced)';
      case QuantizationType.q5_0:
        return '5-bit (Good Quality)';
      case QuantizationType.q5_1:
        return '5-bit (Better Quality)';
      case QuantizationType.q8_0:
        return '8-bit (High Quality)';
      case QuantizationType.f16:
        return '16-bit (Highest Quality)';
    }
  }

  double get compressionRatio {
    switch (this) {
      case QuantizationType.q4_0:
      case QuantizationType.q4_1:
        return 0.25; // 75% size reduction
      case QuantizationType.q5_0:
      case QuantizationType.q5_1:
        return 0.31; // 69% size reduction
      case QuantizationType.q8_0:
        return 0.5; // 50% size reduction
      case QuantizationType.f16:
        return 1.0; // No compression
    }
  }
}

extension ModelTypeExtension on ModelType {
  String get displayName {
    switch (this) {
      case ModelType.translation:
        return 'Translation & Cultural Context';
      case ModelType.tripPlanner:
        return 'AI Trip Planner';
      case ModelType.packingAssistant:
        return 'Smart Packing Assistant';
      case ModelType.culturalContext:
        return 'Cultural Context Generator';
    }
  }

  IconData get icon {
    switch (this) {
      case ModelType.translation:
        return Icons.translate;
      case ModelType.tripPlanner:
        return Icons.map;
      case ModelType.packingAssistant:
        return Icons.luggage;
      case ModelType.culturalContext:
        return Icons.info;
    }
  }
}
