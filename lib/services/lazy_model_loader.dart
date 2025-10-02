import 'package:flutter/material.dart';
import 'llama_cpp_service.dart';
import 'native_ml_service.dart';

/// Lazy Model Loader - Loads heavy ML models only when specific tabs are opened
/// This keeps the app responsive and manages memory efficiently
class LazyModelLoader {
  static final LazyModelLoader _instance = LazyModelLoader._internal();
  factory LazyModelLoader() => _instance;
  LazyModelLoader._internal();

  // Track which models are loaded per tab
  final Map<String, bool> _tabModelsLoaded = {
    'translator': false,
    'trip_planner': false,
    'packing_list': false,
  };

  // Track loading states
  final Map<String, bool> _tabModelsLoading = {
    'translator': false,
    'trip_planner': false,
    'packing_list': false,
  };

  // Model usage tracking for memory management
  final Map<String, DateTime> _lastUsed = {};

  /// Load models for specific tab (called when tab is opened)
  Future<void> loadModelsForTab(String tabName) async {
    final normalizedTab = tabName.toLowerCase();
    
    if (_tabModelsLoaded[normalizedTab] == true) {
      debugPrint('Models for $tabName already loaded');
      _updateLastUsed(normalizedTab);
      return;
    }

    if (_tabModelsLoading[normalizedTab] == true) {
      debugPrint('Models for $tabName already loading');
      return;
    }

    try {
      _tabModelsLoading[normalizedTab] = true;
      debugPrint('🚀 Lazy loading models for $tabName tab...');

      switch (normalizedTab) {
        case 'translator':
          await _loadTranslatorModels();
          break;
        case 'trip_planner':
          await _loadTripPlannerModels();
          break;
        case 'packing_list':
          await _loadPackingListModels();
          break;
        default:
          throw Exception('Unknown tab: $tabName');
      }

      _tabModelsLoaded[normalizedTab] = true;
      _updateLastUsed(normalizedTab);
      debugPrint('✅ Models loaded successfully for $tabName');
    } catch (e) {
      debugPrint('❌ Failed to load models for $tabName: $e');
      rethrow;
    } finally {
      _tabModelsLoading[normalizedTab] = false;
    }
  }

  /// Load translation models (LLaMA-2 + TensorFlow Lite)
  Future<void> _loadTranslatorModels() async {
    try {
      // Load LLaMA.cpp translation model
      await LlamaCppService().loadModelForTab('translator');
      
      // Load TensorFlow Lite translation model
      try {
        await NativeMLService().loadModelLazily('translation');
      } catch (e) {
        debugPrint('TensorFlow Lite translation model not available: $e');
      }
      
      debugPrint('Translation models loaded');
    } catch (e) {
      throw Exception('Failed to load translation models: $e');
    }
  }

  /// Load trip planner models (Mistral 7B)
  Future<void> _loadTripPlannerModels() async {
    try {
      // Load LLaMA.cpp trip planning model
      await LlamaCppService().loadModelForTab('trip_planner');
      
      debugPrint('Trip planner models loaded');
    } catch (e) {
      throw Exception('Failed to load trip planner models: $e');
    }
  }

  /// Load packing list models (Phi-3 Mini)
  Future<void> _loadPackingListModels() async {
    try {
      // Load LLaMA.cpp packing assistant model
      await LlamaCppService().loadModelForTab('packing_list');
      
      debugPrint('Packing list models loaded');
    } catch (e) {
      throw Exception('Failed to load packing list models: $e');
    }
  }

  /// Unload models for tab (when tab is not used for a while)
  Future<void> unloadModelsForTab(String tabName) async {
    final normalizedTab = tabName.toLowerCase();
    
    if (_tabModelsLoaded[normalizedTab] != true) {
      return;
    }

    try {
      debugPrint('🗑️ Unloading models for $tabName tab...');

      switch (normalizedTab) {
        case 'translator':
          await NativeMLService().unloadModel('translation');
          break;
        case 'trip_planner':
          // Unload trip planner models
          break;
        case 'packing_list':
          // Unload packing list models
          break;
      }

      _tabModelsLoaded[normalizedTab] = false;
      _lastUsed.remove(normalizedTab);
      debugPrint('✅ Models unloaded for $tabName');
    } catch (e) {
      debugPrint('❌ Failed to unload models for $tabName: $e');
    }
  }

  /// Check if models are loaded for a specific tab
  bool areModelsLoadedForTab(String tabName) {
    return _tabModelsLoaded[tabName.toLowerCase()] ?? false;
  }

  /// Check if models are currently loading for a specific tab
  bool areModelsLoadingForTab(String tabName) {
    return _tabModelsLoading[tabName.toLowerCase()] ?? false;
  }

  /// Update last used time for memory management
  void _updateLastUsed(String tabName) {
    _lastUsed[tabName] = DateTime.now();
  }

  /// Automatic memory management - unload unused models
  Future<void> cleanupUnusedModels({int timeoutMinutes = 10}) async {
    final now = DateTime.now();
    final tabsToUnload = <String>[];

    for (final entry in _lastUsed.entries) {
      final tabName = entry.key;
      final lastUsed = entry.value;
      final minutesUnused = now.difference(lastUsed).inMinutes;

      if (minutesUnused > timeoutMinutes && _tabModelsLoaded[tabName] == true) {
        tabsToUnload.add(tabName);
      }
    }

    for (final tabName in tabsToUnload) {
      await unloadModelsForTab(tabName);
    }

    if (tabsToUnload.isNotEmpty) {
      debugPrint('🧹 Cleaned up unused models for: ${tabsToUnload.join(', ')}');
    }
  }

  /// Preload models for frequently used tabs
  Future<void> preloadFrequentlyUsedModels() async {
    try {
      // Preload translator models (most commonly used)
      await loadModelsForTab('translator');
      debugPrint('🚀 Preloaded frequently used models');
    } catch (e) {
      debugPrint('Failed to preload models: $e');
    }
  }

  /// Get memory usage statistics
  Map<String, dynamic> getMemoryStats() {
    final loadedTabs = _tabModelsLoaded.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key)
        .toList();

    final loadingTabs = _tabModelsLoading.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key)
        .toList();

    return {
      'loaded_tabs': loadedTabs,
      'loading_tabs': loadingTabs,
      'total_loaded': loadedTabs.length,
      'last_used': _lastUsed.map((key, value) => MapEntry(key, value.toIso8601String())),
    };
  }

  /// Force unload all models to free memory
  Future<void> unloadAllModels() async {
    debugPrint('🗑️ Force unloading all models...');
    
    for (final tabName in _tabModelsLoaded.keys.toList()) {
      if (_tabModelsLoaded[tabName] == true) {
        await unloadModelsForTab(tabName);
      }
    }
    
    debugPrint('✅ All models unloaded');
  }

  /// Get loading status for UI
  String getLoadingStatusForTab(String tabName) {
    final normalizedTab = tabName.toLowerCase();
    
    if (_tabModelsLoading[normalizedTab] == true) {
      return 'Loading models...';
    } else if (_tabModelsLoaded[normalizedTab] == true) {
      return 'Models ready';
    } else {
      return 'Models not loaded';
    }
  }
}
