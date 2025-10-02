import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../widgets/packing_list_widgets.dart';
import '../services/packing_list_service.dart';
import '../services/weather_service.dart';
import '../models/packing_item.dart';

class PackingListScreen extends StatefulWidget {
  const PackingListScreen({super.key});

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Packing List'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.add),
              text: 'Generate List',
            ),
            Tab(
              icon: Icon(Icons.list),
              text: 'My Lists',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          GeneratePackingListTab(),
          MyPackingListsTab(),
        ],
      ),
    );
  }
}

class GeneratePackingListTab extends StatefulWidget {
  const GeneratePackingListTab({super.key});

  @override
  State<GeneratePackingListTab> createState() => _GeneratePackingListTabState();
}

class _GeneratePackingListTabState extends State<GeneratePackingListTab> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _durationController = TextEditingController();
  String _selectedSeason = 'summer';
  String _selectedTripType = 'leisure';
  String? _weatherInfo;

  @override
  void dispose() {
    _destinationController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Generate Packing List',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tell us about your trip and we\'ll create a personalized packing list!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),

                // Destination input
                TextFormField(
                  controller: _destinationController,
                  decoration: const InputDecoration(
                    labelText: 'Destination',
                    hintText: 'e.g., Tokyo, Japan',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a destination';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Duration input
                TextFormField(
                  controller: _durationController,
                  decoration: const InputDecoration(
                    labelText: 'Duration (days)',
                    hintText: 'e.g., 7',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter duration';
                    }
                    final duration = int.tryParse(value);
                    if (duration == null || duration < 1) {
                      return 'Please enter a valid duration';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Season selection
                Text(
                  'Season',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    'spring',
                    'summer',
                    'autumn',
                    'winter',
                  ].map((season) {
                    return FilterChip(
                      label: Text(season.capitalize()),
                      selected: _selectedSeason == season,
                      onSelected: (selected) {
                        setState(() {
                          _selectedSeason = season;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Trip type selection
                Text(
                  'Trip Type',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    'leisure',
                    'business',
                    'adventure',
                    'family',
                    'beach',
                    'mountain',
                  ].map((type) {
                    return FilterChip(
                      label: Text(type.capitalize()),
                      selected: _selectedTripType == type,
                      onSelected: (selected) {
                        setState(() {
                          _selectedTripType = type;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Weather info (optional)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wb_sunny,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _weatherInfo ?? 'Weather information will be fetched automatically',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Generate button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: appProvider.isLoading ? null : _generatePackingList,
                    icon: appProvider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(appProvider.isLoading ? 'Generating...' : 'Generate Packing List'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),

                if (appProvider.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            appProvider.errorMessage!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _generatePackingList() async {
    if (!_formKey.currentState!.validate()) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final duration = int.parse(_durationController.text);

    try {
      appProvider.setLoading(true);
      appProvider.clearError();

      // Fetch weather information
      String? weatherInfo;
      try {
        final weather = await WeatherService().getWeatherForLocation(_destinationController.text);
        weatherInfo = '${weather.condition}, ${weather.temperature}°C, ${weather.description}';
      } catch (e) {
        // Weather fetch failed, continue without weather info
        weatherInfo = 'Weather information unavailable';
      }

      final packingList = await PackingListService().generatePackingList(
        destination: _destinationController.text,
        duration: duration,
        season: _selectedSeason,
        tripType: _selectedTripType,
        weatherInfo: weatherInfo,
      );

      await appProvider.addPackingList(packingList);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Packing list generated successfully!')),
        );
      }

      // Reset form
      _destinationController.clear();
      _durationController.clear();
      setState(() {
        _selectedSeason = 'summer';
        _selectedTripType = 'leisure';
        _weatherInfo = null;
      });
    } catch (e) {
      appProvider.setError('Failed to generate packing list: $e');
    } finally {
      appProvider.setLoading(false);
    }
  }

}

class MyPackingListsTab extends StatefulWidget {
  const MyPackingListsTab({super.key});

  @override
  State<MyPackingListsTab> createState() => _MyPackingListsTabState();
}

class _MyPackingListsTabState extends State<MyPackingListsTab> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        if (appProvider.packingLists.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.checklist_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No packing lists yet',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Generate your first packing list!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: appProvider.packingLists.length,
          itemBuilder: (context, index) {
            final packingList = appProvider.packingLists[index];
            return PackingListCard(packingList: packingList);
          },
        );
      },
    );
  }
}

