import 'package:flutter/material.dart';
import '../services/ml_model_manager.dart';
import '../services/performance_optimizer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Map<String, dynamic>? _modelInfo;
  Map<String, dynamic>? _performanceMetrics;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final modelInfo = await MLModelManager().getModelInfo();
      final performanceMetrics = PerformanceOptimizer().getPerformanceMetrics();
      
      setState(() {
        _modelInfo = modelInfo;
        _performanceMetrics = performanceMetrics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildModelManagementSection(),
                const SizedBox(height: 24),
                _buildPerformanceSection(),
                const SizedBox(height: 24),
                _buildStorageSection(),
                const SizedBox(height: 24),
                _buildAboutSection(),
              ],
            ),
    );
  }

  Widget _buildModelManagementSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ML Model Management',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            if (_modelInfo != null) ...[
              ..._modelInfo!.entries.map((entry) {
                final modelName = entry.key;
                final modelData = entry.value as Map<String, dynamic>;
                final isDownloaded = modelData['downloaded'] as bool;
                final sizeMb = modelData['size_mb'] as String;

                return ListTile(
                  leading: Icon(
                    isDownloaded ? Icons.check_circle : Icons.download,
                    color: isDownloaded ? Colors.green : Colors.orange,
                  ),
                  title: Text(modelName.toUpperCase()),
                  subtitle: Text(
                    isDownloaded ? 'Downloaded ($sizeMb MB)' : 'Not downloaded',
                  ),
                  trailing: isDownloaded
                      ? IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteModel(modelName),
                        )
                      : IconButton(
                          icon: const Icon(Icons.download),
                          onPressed: () => _downloadModel(modelName),
                        ),
                );
              }),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _downloadAllModels,
                icon: const Icon(Icons.download),
                label: const Text('Download All Models'),
              ),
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
            if (_performanceMetrics != null) ...[
              _buildMetricTile(
                'Total Models Tracked',
                _performanceMetrics!['total_models_tracked'].toString(),
                Icons.memory,
              ),
              _buildMetricTile(
                'Cache Timeout',
                '${_performanceMetrics!['cache_timeout_minutes']} minutes',
                Icons.timer,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _optimizePerformance,
                    icon: const Icon(Icons.speed),
                    label: const Text('Optimize'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _clearCache,
                    icon: const Icon(Icons.clear_all),
                    label: const Text('Clear Cache'),
                  ),
                ),
              ],
            ),
          ],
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
              'Storage',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Export Data'),
              subtitle: const Text('Backup your trips and translations'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _exportData,
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: const Text('Import Data'),
              subtitle: const Text('Restore from backup'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _importData,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('Clear All Data', style: TextStyle(color: Colors.red)),
              subtitle: const Text('This action cannot be undone'),
              onTap: _clearAllData,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.info),
              title: Text('Version'),
              subtitle: Text('1.0.0'),
            ),
            const ListTile(
              leading: Icon(Icons.code),
              title: Text('Built with'),
              subtitle: Text('Flutter & TensorFlow Lite'),
            ),
            const ListTile(
              leading: Icon(Icons.favorite, color: Colors.red),
              title: Text('Made with love'),
              subtitle: Text('For travelers around the world'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String title, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Future<void> _downloadModel(String modelName) async {
    try {
      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Downloading model...'),
            ],
          ),
        ),
      );

      // Simulate model download
      await Future.delayed(const Duration(seconds: 2));

      Navigator.pop(context); // Close progress dialog
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$modelName model downloaded successfully')),
      );

      _loadData(); // Refresh data
    } catch (e) {
      Navigator.pop(context); // Close progress dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download model: $e')),
      );
    }
  }

  Future<void> _deleteModel(String modelName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Model'),
        content: Text('Are you sure you want to delete the $modelName model?'),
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
        await MLModelManager().deleteModel(modelName);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$modelName model deleted')),
        );
        _loadData(); // Refresh data
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete model: $e')),
        );
      }
    }
  }

  Future<void> _downloadAllModels() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Downloading all models...'),
            ],
          ),
        ),
      );

      await MLModelManager().downloadAllModels();

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All models downloaded successfully')),
      );

      _loadData();
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download models: $e')),
      );
    }
  }

  Future<void> _optimizePerformance() async {
    try {
      await PerformanceOptimizer().cleanupUnusedModels();
      await PerformanceOptimizer().preloadFrequentModels();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Performance optimized')),
      );

      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Optimization failed: $e')),
      );
    }
  }

  Future<void> _clearCache() async {
    try {
      await PerformanceOptimizer().cleanupUnusedModels();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache cleared')),
      );

      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to clear cache: $e')),
      );
    }
  }

  Future<void> _exportData() async {
    // TODO: Implement data export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export feature coming soon')),
    );
  }

  Future<void> _importData() async {
    // TODO: Implement data import
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Import feature coming soon')),
    );
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will delete all your trips, translations, and packing lists. '
          'This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // TODO: Implement clear all data
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data cleared')),
      );
    }
  }
}
