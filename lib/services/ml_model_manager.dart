import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class MLModelManager {
  static final MLModelManager _instance = MLModelManager._internal();
  factory MLModelManager() => _instance;
  MLModelManager._internal();

  static const String _translationModelUrl = 'https://example.com/models/translation_model.tflite';
  static const String _tripPlannerModelUrl = 'https://example.com/models/trip_planner_model.tflite';
  
  bool _isInitialized = false;
  String? _modelsDirectory;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final appDir = await getApplicationDocumentsDirectory();
      _modelsDirectory = '${appDir.path}/ml_models';
      
      // Create models directory if it doesn't exist
      final modelsDir = Directory(_modelsDirectory!);
      if (!await modelsDir.exists()) {
        await modelsDir.create(recursive: true);
      }

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize ML Model Manager: $e');
    }
  }

  Future<bool> isModelDownloaded(String modelName) async {
    if (!_isInitialized) await initialize();
    
    final modelPath = '$_modelsDirectory/$modelName.tflite';
    return await File(modelPath).exists();
  }

  Future<String> getModelPath(String modelName) async {
    if (!_isInitialized) await initialize();
    return '$_modelsDirectory/$modelName.tflite';
  }

  Future<void> downloadModel(String modelName, String modelUrl, {
    Function(double)? onProgress,
  }) async {
    if (!_isInitialized) await initialize();

    try {
      final modelPath = await getModelPath(modelName);
      final file = File(modelPath);

      // Check if model already exists
      if (await file.exists()) {
        return; // Model already downloaded
      }

      // Download the model
      final response = await http.get(Uri.parse(modelUrl));
      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);
      } else {
        throw Exception('Failed to download model: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Model download failed: $e');
    }
  }

  Future<void> downloadAllModels({Function(String, double)? onProgress}) async {
    final models = [
      {'name': 'translation', 'url': _translationModelUrl},
      {'name': 'trip_planner', 'url': _tripPlannerModelUrl},
    ];

    for (final model in models) {
      try {
        await downloadModel(
          model['name']!,
          model['url']!,
          onProgress: (progress) => onProgress?.call(model['name']!, progress),
        );
      } catch (e) {
        // Continue downloading other models even if one fails
        print('Failed to download ${model['name']} model: $e');
      }
    }
  }

  Future<void> deleteModel(String modelName) async {
    if (!_isInitialized) await initialize();
    
    final modelPath = await getModelPath(modelName);
    final file = File(modelPath);
    
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteAllModels() async {
    if (!_isInitialized) await initialize();
    
    final modelsDir = Directory(_modelsDirectory!);
    if (await modelsDir.exists()) {
      await modelsDir.delete(recursive: true);
      await modelsDir.create(recursive: true);
    }
  }

  Future<int> getModelSize(String modelName) async {
    if (!_isInitialized) await initialize();
    
    final modelPath = await getModelPath(modelName);
    final file = File(modelPath);
    
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }

  Future<Map<String, dynamic>> getModelInfo() async {
    final models = ['translation', 'trip_planner'];
    final modelInfo = <String, dynamic>{};

    for (final model in models) {
      final isDownloaded = await isModelDownloaded(model);
      final size = isDownloaded ? await getModelSize(model) : 0;
      
      modelInfo[model] = {
        'downloaded': isDownloaded,
        'size_bytes': size,
        'size_mb': (size / (1024 * 1024)).toStringAsFixed(1),
      };
    }

    return modelInfo;
  }

  // Lazy loading - load model only when needed
  Future<void> loadModelLazily(String modelName) async {
    if (!await isModelDownloaded(modelName)) {
      // Model not downloaded, use fallback or download
      throw Exception('Model $modelName not available. Please download first.');
    }
    
    // Here you would load the actual TensorFlow Lite model
    // For now, we'll just simulate loading
    await Future.delayed(const Duration(milliseconds: 500));
  }

  // Model quantization simulation
  Future<void> quantizeModel(String modelName) async {
    if (!_isInitialized) await initialize();
    
    // This would normally involve actual model quantization
    // For now, we'll simulate the process
    await Future.delayed(const Duration(seconds: 2));
    
    // In a real implementation, you would:
    // 1. Load the original model
    // 2. Apply quantization (e.g., convert to 4-bit or 8-bit)
    // 3. Save the quantized model
    // 4. Verify the quantized model works correctly
  }
}
