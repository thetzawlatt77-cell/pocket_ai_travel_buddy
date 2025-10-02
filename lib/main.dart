import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';
import 'providers/app_provider.dart';
import 'utils/app_theme.dart';
import 'services/storage_service.dart';
import 'services/translation_service.dart';
import 'services/trip_planner_service.dart';
import 'services/packing_list_service.dart';
import 'services/weather_service.dart';
import 'services/ml_model_manager.dart';
import 'services/performance_optimizer.dart';
import 'services/camera_service.dart';
import 'services/native_ml_service.dart';
import 'services/llama_cpp_service.dart';
import 'services/lazy_model_loader.dart';
import 'services/platform_channel_service.dart';
import 'services/quantized_model_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  
  // Initialize core services
  await StorageService().initialize();
  
  // Initialize ML and performance services
  await MLModelManager().initialize();
  await NativeMLService().initialize();
  await LlamaCppService().initialize();
  await QuantizedModelManager().initialize();
  await PlatformChannelService().initialize();
  await CameraService().initialize();
  
  // Initialize AI services
  await TranslationService().initialize();
  await TripPlannerService().initialize();
  await PackingListService().initialize();
  
  // Optimize app startup
  await PerformanceOptimizer().optimizeStartup();
  
  runApp(const PocketAITravelBuddy());
}

class PocketAITravelBuddy extends StatelessWidget {
  const PocketAITravelBuddy({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        title: 'Pocket AI Travel Buddy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}