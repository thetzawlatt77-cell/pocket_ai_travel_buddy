import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/lazy_model_loader.dart';
import 'translator_screen.dart';
import 'trip_planner_screen.dart';
import 'packing_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // Load data on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).loadData();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      Provider.of<AppProvider>(context, listen: false).setCurrentTab(index);
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    
    // Lazy load models for the selected tab
    _loadModelsForTab(index);
  }

  void _onPageChanged(int index) {
    setState(() {
      Provider.of<AppProvider>(context, listen: false).setCurrentTab(index);
    });
    
    // Lazy load models for the swiped-to tab
    _loadModelsForTab(index);
  }

  /// Lazy load models based on tab index
  void _loadModelsForTab(int index) {
    final tabNames = ['translator', 'trip_planner', 'packing_list'];
    if (index >= 0 && index < tabNames.length) {
      final tabName = tabNames[index];
      
      // Load models in background without blocking UI
      LazyModelLoader().loadModelsForTab(tabName).catchError((error) {
        debugPrint('Failed to load models for $tabName: $error');
        // Don't show error to user, just log it
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Scaffold(
          body: PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: const [
              TranslatorScreen(),
              TripPlannerScreen(),
              PackingListScreen(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: appProvider.currentTabIndex,
              onTap: _onTabTapped,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              selectedLabelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.translate),
                  activeIcon: Icon(Icons.translate),
                  label: 'Translator',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.map),
                  activeIcon: Icon(Icons.map),
                  label: 'Trip Planner',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.checklist),
                  activeIcon: Icon(Icons.checklist),
                  label: 'Packing List',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
