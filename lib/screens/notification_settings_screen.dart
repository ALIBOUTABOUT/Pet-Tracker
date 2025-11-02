import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _appointmentReminders = true;
  bool _feedingReminders = true;
  bool _dailyReminders = false;
  TimeOfDay _appointmentReminderTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _feedingReminderTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _dailyReminderTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Configure when you want to receive reminders for your pets',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Appointment Reminders'),
            subtitle: const Text('Get notified before appointments'),
            value: _appointmentReminders,
            onChanged: (value) {
              setState(() {
                _appointmentReminders = value;
              });
            },
          ),
          if (_appointmentReminders)
            ListTile(
              title: const Text('Reminder Time'),
              subtitle: Text('${_appointmentReminderTime.format(context)} before appointment'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _selectTime(context, true),
            ),
          const Divider(),
          SwitchListTile(
            title: const Text('Feeding Reminders'),
            subtitle: const Text('Get notified about feeding times'),
            value: _feedingReminders,
            onChanged: (value) {
              setState(() {
                _feedingReminders = value;
              });
            },
          ),
          if (_feedingReminders)
            ListTile(
              title: const Text('Daily Feeding Time'),
              subtitle: Text('Remind me at ${_feedingReminderTime.format(context)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _selectTime(context, false),
            ),
          const Divider(),
          SwitchListTile(
            title: const Text('Daily Pet Care Reminders'),
            subtitle: const Text('Daily reminders for pet care tasks'),
            value: _dailyReminders,
            onChanged: (value) {
              setState(() {
                _dailyReminders = value;
              });
            },
          ),
          if (_dailyReminders)
            ListTile(
              title: const Text('Daily Reminder Time'),
              subtitle: Text('Remind me at ${_dailyReminderTime.format(context)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _selectDailyTime(context),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Test Notifications',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Test if notifications are working properly',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                                 Row(
                   children: [
                     Expanded(
                       child: FilledButton.icon(
                         onPressed: _testNotification,
                         icon: const Icon(Icons.notifications),
                         label: const Text('Test Notification'),
                       ),
                     ),
                   ],
                 ),
                 const SizedBox(height: 16),
                 Row(
                   children: [
                     Expanded(
                       child: OutlinedButton.icon(
                         onPressed: _testScheduledNotification,
                         icon: const Icon(Icons.schedule),
                         label: const Text('Test Scheduled (5s)'),
                       ),
                     ),
                   ],
                 ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isAppointment) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isAppointment ? _appointmentReminderTime : _feedingReminderTime,
    );
    if (picked != null) {
      setState(() {
        if (isAppointment) {
          _appointmentReminderTime = picked;
        } else {
          _feedingReminderTime = picked;
        }
      });
    }
  }

  Future<void> _selectDailyTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _dailyReminderTime,
    );
    if (picked != null) {
      setState(() {
        _dailyReminderTime = picked;
      });
    }
  }

  Future<void> _testNotification() async {
    try {
      final notificationService = Provider.of<NotificationService>(context, listen: false);
      
      // Check if notifications are enabled
      final bool notificationsEnabled = await notificationService.areNotificationsEnabled();
      
      if (!notificationsEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Notifications are disabled. Please enable them in device settings.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      
      // Show immediate notification for testing
      await notificationService.showImmediateNotification(
        id: 999,
        title: 'Pet Tracker Test',
        body: 'Notifications are working! 🐾',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notification sent! Check your notification panel.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _testScheduledNotification() async {
    try {
      final notificationService = Provider.of<NotificationService>(context, listen: false);
      
      // Check if notifications are enabled
      final bool notificationsEnabled = await notificationService.areNotificationsEnabled();
      
      if (!notificationsEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Notifications are disabled. Please enable them in device settings.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
      
      // Schedule notification for 5 seconds from now
      await notificationService.scheduleNotification(
        id: 998,
        title: 'Pet Tracker Scheduled Test',
        body: 'This notification was scheduled 5 seconds ago! 🐾',
        scheduledDate: DateTime.now().add(const Duration(seconds: 5)),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Scheduled notification set for 5 seconds from now'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
} 