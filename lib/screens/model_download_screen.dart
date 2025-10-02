import 'package:flutter/material.dart';
import '../services/native_ml_service.dart';

class ModelDownloadScreen extends StatefulWidget {
  const ModelDownloadScreen({super.key});

  @override
  State<ModelDownloadScreen> createState() => _ModelDownloadScreenState();
}

class _ModelDownloadScreenState extends State<ModelDownloadScreen> {
  Map<String, dynamic>? _modelStatus;
  Map<String, double> _downloadProgress = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadModelStatus();
  }

  Future<void> _loadModelStatus() async {
    try {
      final status = await NativeMLService().getModelStatus();
      setState(() {
        _modelStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load model status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML Models'),
       // subtitle: const Text('Download offline translation models'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(),
                  const SizedBox(height: 24),
                  _buildModelsSection(),
                  const SizedBox(height: 24),
                  _buildStorageSection(),
                  const SizedBox(height: 24),
                  _buildPerformanceSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.download,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Offline ML Models',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Download AI models for offline translation and cultural context. '
              'Models are downloaded once and work without internet.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _downloadAllModels,
                    icon: const Icon(Icons.download),
                    label: const Text('Download All'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _deleteAllModels,
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete All'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelsSection() {
    if (_modelStatus == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Models',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        ...NativeMLService.availableModels.entries.map((entry) {
          final modelName = entry.key;
          final modelInfo = entry.value;
          final status = _modelStatus![modelName] as Map<String, dynamic>?;
          
          return _buildModelCard(modelName, modelInfo, status);
        }),
      ],
    );
  }

  Widget _buildModelCard(String modelName, ModelInfo modelInfo, Map<String, dynamic>? status) {
    final isDownloaded = status?['downloaded'] ?? false;
    final isLoaded = status?['loaded'] ?? false;
    final progress = _downloadProgress[modelName] ?? 0.0;
    final isDownloading = progress > 0 && progress < 1.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isDownloaded ? Icons.check_circle : Icons.download_outlined,
                  color: isDownloaded ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        modelInfo.name.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        modelInfo.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${modelInfo.sizeMB} MB',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Status indicators
            Row(
              children: [
                _buildStatusChip(
                  isDownloaded ? 'Downloaded' : 'Not Downloaded',
                  isDownloaded ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                if (isDownloaded)
                  _buildStatusChip(
                    isLoaded ? 'Loaded' : 'Not Loaded',
                    isLoaded ? Colors.blue : Colors.grey,
                  ),
              ],
            ),
            
            // Progress bar for downloading
            if (isDownloading) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 4),
              Text(
                'Downloading... ${(progress * 100).toInt()}%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            
            // Action buttons
            const SizedBox(height: 12),
            Row(
              children: [
                if (!isDownloaded && !isDownloading)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _downloadModel(modelName),
                      icon: const Icon(Icons.download),
                      label: const Text('Download'),
                    ),
                  ),
                if (isDownloaded && !isLoaded)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _loadModel(modelName),
                      icon: const Icon(Icons.memory),
                      label: const Text('Load'),
                    ),
                  ),
                if (isDownloaded && isLoaded)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _unloadModel(modelName),
                      icon: const Icon(Icons.memory),
                      label: const Text('Unload'),
                    ),
                  ),
                if (isDownloaded) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _deleteModel(modelName),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStorageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Storage Usage',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            FutureBuilder<double>(
              future: NativeMLService().getTotalModelSize(),
              builder: (context, snapshot) {
                final totalSize = snapshot.data ?? 0.0;
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Model Size:'),
                        Text(
                          '${totalSize.toStringAsFixed(1)} MB',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: totalSize / 100, // Assume 100MB is "full"
                      backgroundColor: Colors.grey.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        totalSize > 80 ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            FutureBuilder<bool>(
              future: NativeMLService().supportsGPUAcceleration(),
              builder: (context, snapshot) {
                final supportsGPU = snapshot.data ?? false;
                return Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        supportsGPU ? Icons.check_circle : Icons.warning,
                        color: supportsGPU ? Colors.green : Colors.orange,
                      ),
                      title: const Text('GPU Acceleration'),
                      subtitle: Text(
                        supportsGPU ? 'Available' : 'Not Available (CPU only)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _optimizePerformance,
                        icon: const Icon(Icons.speed),
                        label: const Text('Optimize Performance'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadModel(String modelName) async {
    try {
      setState(() {
        _downloadProgress[modelName] = 0.0;
      });

      await NativeMLService().downloadModel(
        modelName,
        onProgress: (progress) {
          setState(() {
            _downloadProgress[modelName] = progress;
          });
        },
      );

      setState(() {
        _downloadProgress.remove(modelName);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$modelName model downloaded successfully')),
      );

      _loadModelStatus();
    } catch (e) {
      setState(() {
        _downloadProgress.remove(modelName);
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download $modelName: $e')),
      );
    }
  }

  Future<void> _loadModel(String modelName) async {
    try {
      await NativeMLService().loadModelLazily(modelName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$modelName model loaded')),
      );
      _loadModelStatus();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load $modelName: $e')),
      );
    }
  }

  Future<void> _unloadModel(String modelName) async {
    try {
      await NativeMLService().unloadModel(modelName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$modelName model unloaded')),
      );
      _loadModelStatus();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to unload $modelName: $e')),
      );
    }
  }

  Future<void> _deleteModel(String modelName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Model'),
        content: Text('Are you sure you want to delete the $modelName model? You can download it again later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await NativeMLService().deleteModel(modelName);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$modelName model deleted')),
        );
        _loadModelStatus();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete $modelName: $e')),
        );
      }
    }
  }

  Future<void> _downloadAllModels() async {
    try {
      await NativeMLService().downloadAllModels(
        onProgress: (modelName, progress) {
          setState(() {
            _downloadProgress[modelName] = progress;
          });
        },
      );

      setState(() {
        _downloadProgress.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All models downloaded successfully')),
      );

      _loadModelStatus();
    } catch (e) {
      setState(() {
        _downloadProgress.clear();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download models: $e')),
      );
    }
  }

  Future<void> _deleteAllModels() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Models'),
        content: const Text('Are you sure you want to delete all downloaded models? This will free up storage but you\'ll need to download them again to use offline features.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        for (final modelName in NativeMLService.availableModels.keys) {
          await NativeMLService().deleteModel(modelName);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All models deleted')),
        );
        
        _loadModelStatus();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete models: $e')),
        );
      }
    }
  }

  Future<void> _optimizePerformance() async {
    try {
      await NativeMLService().optimizePerformance();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Performance optimized')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Optimization failed: $e')),
      );
    }
  }
}
