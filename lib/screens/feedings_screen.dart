import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/feeding.dart';
import '../providers/pet_provider.dart';
import '../widgets/feeding_card.dart';
import '../widgets/empty_state.dart';
import 'add_feeding_screen.dart';

class FeedingsScreen extends StatelessWidget {
  const FeedingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feeding Records'),
      ),
      body: Consumer<PetProvider>(
        builder: (context, petProvider, child) {
          final feedings = petProvider.feedings;
          final pets = petProvider.pets;

          if (pets.isEmpty) {
            return EmptyState(
              icon: Icons.pets,
              message: 'Add a pet first before logging feedings',
              actionLabel: 'Add Pet',
              onActionPressed: () {
                Navigator.pop(context); // Go back to home screen
                // The home screen should have a way to add pets
              },
            );
          }

          if (feedings.isEmpty) {
            return EmptyState(
              icon: Icons.restaurant,
              message: 'No feeding records yet',
              actionLabel: 'Add Feeding',
              onActionPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddFeedingScreen(),
                  ),
                );
              },
            );
          }

          // Sort feedings by date (most recent first)
          final sortedFeedings = List<Feeding>.from(feedings)
            ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

          // Group feedings by day
          final Map<String, List<Feeding>> groupedFeedings = {};
          for (var feeding in sortedFeedings) {
            final date = DateTime(feeding.dateTime.year, feeding.dateTime.month,
                feeding.dateTime.day);
            final dateStr = date.toString().split(' ')[0]; // YYYY-MM-DD
            if (!groupedFeedings.containsKey(dateStr)) {
              groupedFeedings[dateStr] = [];
            }
            groupedFeedings[dateStr]!.add(feeding);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: groupedFeedings.length,
            itemBuilder: (context, index) {
              final dateStr = groupedFeedings.keys.elementAt(index);
              final feedingsForDay = groupedFeedings[dateStr]!;
              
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
                  ...feedingsForDay.map((feeding) {
                    final pet = petProvider.getPetById(feeding.petId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: FeedingCard(
                        feeding: feeding,
                        pet: pet,
                        onEdit: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AddFeedingScreen(
                                feeding: feeding,
                                preSelectedPetId: pet.id,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                  if (index < groupedFeedings.length - 1)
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
              builder: (context) => const AddFeedingScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}