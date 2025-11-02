import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity.dart';
import '../providers/pet_provider.dart';
import '../widgets/activity_card.dart';
import '../widgets/empty_state.dart';
import 'add_activity_screen.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Records'),
      ),
      body: Consumer<PetProvider>(
        builder: (context, petProvider, child) {
          final activities = petProvider.activities;
          final pets = petProvider.pets;

          if (pets.isEmpty) {
            return EmptyState(
              icon: Icons.pets,
              message: 'Add a pet first before logging activities',
              actionLabel: 'Add Pet',
              onActionPressed: () {
                Navigator.pop(context); // Go back to home screen
                // The home screen should have a way to add pets
              },
            );
          }

          if (activities.isEmpty) {
            return EmptyState(
              icon: Icons.directions_walk,
              message: 'No activity records yet',
              actionLabel: 'Add Activity',
              onActionPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddActivityScreen(),
                  ),
                );
              },
            );
          }

          // Sort activities by date (most recent first)
          final sortedActivities = List<Activity>.from(activities)
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

          // Group activities by day
          final Map<String, List<Activity>> groupedActivities = {};
          for (var activity in sortedActivities) {
            final date = DateTime(activity.dateTime.year, activity.dateTime.month,
                activity.dateTime.day);
            final dateStr = date.toString().split(' ')[0]; // YYYY-MM-DD
            if (!groupedActivities.containsKey(dateStr)) {
              groupedActivities[dateStr] = [];
            }
            groupedActivities[dateStr]!.add(activity);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: groupedActivities.length,
            itemBuilder: (context, index) {
              final dateStr = groupedActivities.keys.elementAt(index);
              final activitiesForDay = groupedActivities[dateStr]!;
              
              // Format the date for display
              final date = DateTime.parse(dateStr);
              final now = DateTime.now();
              final yesterday = DateTime(now.year, now.month, now.day - 1);
              
              String dateDisplay;
              if (date.year == now.year && 
                  date.month == now.month && 
                  date.day == now.day) {
                dateDisplay = 'Today';
              } else if (date.year == yesterday.year && 
                         date.month == yesterday.month && 
                         date.day == yesterday.day) {
                dateDisplay = 'Yesterday';
              } else {
                // Format as Month Day, Year
                final months = [
                  'January', 'February', 'March', 'April', 'May', 'June',
                  'July', 'August', 'September', 'October', 'November', 'December'
                ];
                dateDisplay = '${months[date.month - 1]} ${date.day}, ${date.year}';
              }
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      dateDisplay,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...activitiesForDay.map((activity) {
                    final pet = petProvider.getPetById(activity.petId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: ActivityCard(
                        activity: activity,
                        pet: pet,
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddActivityScreen(
                                activity: activity,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                  if (index < groupedActivities.length - 1)
                    const Divider(height: 32),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddActivityScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}