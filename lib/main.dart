import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'providers/pet_provider.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'services/theme_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/appointments_screen.dart';
import 'screens/feedings_screen.dart';
import 'screens/activities_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services in parallel for faster startup
  final databaseService = DatabaseService();
  final notificationService = NotificationService();
  final themeService = ThemeService();
  
  // Initialize services in parallel
  await Future.wait([
    databaseService.init(),
    notificationService.init(),
    themeService.init(),
  ]);
  
  // Initialize timezone and orientation
  tz_data.initializeTimeZones();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Request notification permissions after initialization
  await notificationService.requestPermissions();
  
  runApp(MyApp(
    databaseService: databaseService,
    notificationService: notificationService,
    themeService: themeService,
  ));
}

class MyApp extends StatelessWidget {
  final DatabaseService databaseService;
  final NotificationService notificationService;
  final ThemeService themeService;
  
  const MyApp({
    super.key,
    required this.databaseService,
    required this.notificationService,
    required this.themeService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PetProvider(databaseService)),
        ChangeNotifierProvider.value(value: themeService),
        Provider.value(value: notificationService),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Pet Tracker',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.themeMode,
            home: const LoginScreen(),
          );
        },
      ),
    );
  }
}

class PetTrackerApp extends StatefulWidget {
  const PetTrackerApp({super.key});

  @override
  State<PetTrackerApp> createState() => _PetTrackerAppState();
}

class _PetTrackerAppState extends State<PetTrackerApp> {
  int _selectedIndex = 0;
  
  static final List<Widget> _screens = [
    const HomeScreen(),
    const AppointmentsScreen(),
    const FeedingsScreen(),
    const ActivitiesScreen(),
    const SettingsScreen(),
  ];
  
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    // Load data when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PetProvider>(context, listen: false).loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Appointments',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant),
            label: 'Feeding',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_walk_outlined),
            selectedIcon: Icon(Icons.directions_walk),
            label: 'Activities',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
