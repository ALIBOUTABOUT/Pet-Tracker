import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart';
import '../services/dummy_data_service.dart';
import '../providers/pet_provider.dart';
import 'notification_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    final isDarkMode = themeService.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(
              isDarkMode ? Icons.dark_mode : Icons.light_mode,
            ),
            title: const Text('Dark Mode'),
            trailing: Switch(
              value: isDarkMode,
              onChanged: (value) {
                themeService.setThemeMode(
                    value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            subtitle: const Text('Manage feeding and appointment reminders'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationSettingsScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.data_array),
            title: const Text('Load Sample Data'),
            subtitle: const Text('Add example pets and records'),
            onTap: () {
              _showLoadSampleDataDialog(context, petProvider);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Clear All Data', 
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text('Delete all pets and records'),
            onTap: () {
              _showClearDataDialog(context, petProvider);
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Pet Tracker v1.0.0'),
                SizedBox(height: 4),
                Text('A simple app to track your pets\'s health, appointments, feeding, and activities.'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLoadSampleDataDialog(BuildContext context, PetProvider petProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Load Sample Data'),
          content: const Text(
            'This will add example pets with appointments, feedings, and activities. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final dummyDataService = DummyDataService(petProvider);
                dummyDataService.loadDummyData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sample data loaded successfully!'),
                  ),
                );
              },
              child: const Text('Load Data'),
            ),
          ],
        );
      },
    );
  }

  void _showClearDataDialog(BuildContext context, PetProvider petProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All Data'),
          content: const Text(
            'This will permanently delete all pets, appointments, feedings, and activities. This action cannot be undone. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                petProvider.clearAllData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All data has been cleared'),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Clear All Data'),
            ),
          ],
        );
      },
    );
  }
}