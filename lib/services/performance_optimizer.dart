import 'dart:isolate';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'ml_model_manager.dart';

class PerformanceOptimizer {
  static final PerformanceOptimizer _instance = PerformanceOptimizer._internal();
  factory PerformanceOptimizer() => _instance;
  PerformanceOptimizer._internal();

  final Map<String, bool> _loadedModels = {};
  final Map<String, DateTime> _modelLastUsed = {};
  final int _modelCacheTimeoutMinutes = 30;

  // Lazy loading implementation
  Future<T> lazyLoadAndExecute<T>(
    String modelName,
    Future<T> Function() modelOperation,
  ) async {
    try {
      // Check if model is already loaded and not expired
      if (!_isModelCacheValid(modelName)) {
        await _loadModelLazily(modelName);
      }

      // Update last used time
      _modelLastUsed[modelName] = DateTime.now();

      // Execute the operation
      return await modelOperation();
    } catch (e) {
      throw Exception('Lazy loading failed for $modelName: $e');
    }
  }

  // Check if model cache is still valid
  bool _isModelCacheValid(String modelName) {
    if (!_loadedModels.containsKey(modelName) || !_loadedModels[modelName]!) {
      return false;
    }

    final lastUsed = _modelLastUsed[modelName];
    if (lastUsed == null) return false;

    final now = DateTime.now();
    final difference = now.difference(lastUsed).inMinutes;
    
    return difference < _modelCacheTimeoutMinutes;
  }

  // Load model lazily
  Future<void> _loadModelLazily(String modelName) async {
    if (_loadedModels[modelName] == true) return;

    try {
      await MLModelManager().loadModelLazily(modelName);
      _loadedModels[modelName] = true;
      _modelLastUsed[modelName] = DateTime.now();
    } catch (e) {
      _loadedModels[modelName] = false;
      rethrow;
    }
  }

  // Unload unused models to free memory
  Future<void> cleanupUnusedModels() async {
    final now = DateTime.now();
    final modelsToUnload = <String>[];

    for (final entry in _modelLastUsed.entries) {
      final modelName = entry.key;
      final lastUsed = entry.value;
      final minutesSinceLastUse = now.difference(lastUsed).inMinutes;

      if (minutesSinceLastUse > _modelCacheTimeoutMinutes) {
        modelsToUnload.add(modelName);
      }
    }

    for (final modelName in modelsToUnload) {
      await _unloadModel(modelName);
    }
  }

  // Unload a specific model
  Future<void> _unloadModel(String modelName) async {
    _loadedModels[modelName] = false;
    _modelLastUsed.remove(modelName);
    // In a real implementation, you would dispose of the TensorFlow Lite interpreter
  }

  // Background processing using isolates
  Future<T> runInBackground<T>(
    Future<T> Function() computation,
  ) async {
    if (kIsWeb) {
      // Web doesn't support isolates, run on main thread
      return await computation();
    }

    try {
      return await compute(_backgroundWrapper<T>, computation);
    } catch (e) {
      // Fallback to main thread if isolate fails
      return await computation();
    }
  }

  // Memory optimization - batch processing
  Future<List<T>> batchProcess<T, U>(
    List<U> items,
    Future<T> Function(U) processor, {
    int batchSize = 10,
    Duration? delay,
  }) async {
    final results = <T>[];
    
    for (int i = 0; i < items.length; i += batchSize) {
      final batch = items.skip(i).take(batchSize).toList();
      final batchResults = await Future.wait(
        batch.map((item) => processor(item)),
      );
      
      results.addAll(batchResults);
      
      // Optional delay between batches to prevent overwhelming the system
      if (delay != null && i + batchSize < items.length) {
        await Future.delayed(delay);
      }
    }
    
    return results;
  }

  // Preload frequently used models
  Future<void> preloadFrequentModels() async {
    final frequentModels = ['translation']; // Most commonly used
    
    for (final modelName in frequentModels) {
      try {
        await _loadModelLazily(modelName);
      } catch (e) {
        // Continue with other models if one fails
        debugPrint('Failed to preload $modelName: $e');
      }
    }
  }

  // Memory usage monitoring
  Map<String, dynamic> getMemoryUsage() {
    return {
      'loaded_models': _loadedModels.length,
      'active_models': _loadedModels.values.where((loaded) => loaded).length,
      'model_cache': _loadedModels.keys.toList(),
      'last_cleanup': DateTime.now().toIso8601String(),
    };
  }

  // Performance metrics
  Map<String, dynamic> getPerformanceMetrics() {
    final now = DateTime.now();
    final modelUsageStats = <String, Map<String, dynamic>>{};

    for (final entry in _modelLastUsed.entries) {
      final modelName = entry.key;
      final lastUsed = entry.value;
      final minutesSinceLastUse = now.difference(lastUsed).inMinutes;

      modelUsageStats[modelName] = {
        'last_used': lastUsed.toIso8601String(),
        'minutes_since_last_use': minutesSinceLastUse,
        'is_loaded': _loadedModels[modelName] ?? false,
      };
    }

    return {
      'model_usage': modelUsageStats,
      'cache_timeout_minutes': _modelCacheTimeoutMinutes,
      'total_models_tracked': _loadedModels.length,
    };
  }

  // Optimize app startup
  Future<void> optimizeStartup() async {
    // Run cleanup in background
    cleanupUnusedModels().ignore();
    
    // Preload essential models
    preloadFrequentModels().ignore();
  }

  // Dispose resources
  Future<void> dispose() async {
    for (final modelName in _loadedModels.keys.toList()) {
      await _unloadModel(modelName);
    }
    _loadedModels.clear();
    _modelLastUsed.clear();
  }
}

// Helper function for background processing
Future<T> _backgroundWrapper<T>(Future<T> Function() computation) async {
  return await computation();
}
