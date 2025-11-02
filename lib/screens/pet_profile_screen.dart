import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/appointment_card.dart';
import '../widgets/feeding_card.dart';
import '../widgets/activity_card.dart';
import '../widgets/empty_state.dart';
import 'add_pet_screen.dart';
import 'add_appointment_screen.dart';
import 'add_feeding_screen.dart';
import 'add_activity_screen.dart';
import 'package:intl/intl.dart';

class PetProfileScreen extends StatelessWidget {
  final Pet pet;

  const PetProfileScreen({Key? key, required this.pet}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(pet.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPetScreen(pet: pet),
                  ),
                );
              },
              tooltip: 'Edit Pet',
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Info'),
              Tab(text: 'Health'),
              Tab(text: 'Activities'),
            ],
          ),
        ),
        body: Consumer<PetProvider>(
          builder: (context, petProvider, child) {
            // Get updated pet data
            final updatedPet = petProvider.pets.firstWhere(
              (p) => p.id == pet.id,
              orElse: () => pet,
            );

            final appointments = petProvider.getAppointmentsForPet(updatedPet.id!);
            final feedings = petProvider.getFeedingsForPet(updatedPet.id!);
            final activities = petProvider.getActivitiesForPet(updatedPet.id!);

            return TabBarView(
              children: [
                _buildInfoTab(context, updatedPet),
                _buildHealthTab(context, updatedPet, appointments, petProvider),
                _buildActivitiesTab(
                  context,
                  updatedPet,
                  feedings,
                  activities,
                  petProvider,
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _showAddActionDialog(context);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildInfoTab(BuildContext context, Pet pet) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('MMMM d, yyyy');
    final age = _calculateAge(pet.birthDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                PetAvatar(
                  photoPath: pet.photoPath,
                  size: 120,
                  name: pet.name,
                  species: pet.species,
                ),
                const SizedBox(height: 16),
                Text(
                  pet.name,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${pet.species} • ${pet.breed}',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildInfoItem(
            context,
            'Age',
            age,
            Icons.cake,
          ),
          _buildInfoItem(
            context,
            'Birth Date',
            dateFormat.format(pet.birthDate),
            Icons.calendar_today,
          ),
          _buildInfoItem(
            context,
            'Weight',
            '${pet.weight} kg',
            Icons.monitor_weight,
          ),
          if (pet.notes != null && pet.notes!.isNotEmpty) ...[  
            const SizedBox(height: 24),
            Text(
              'Notes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pet.notes!,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: theme.colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTab(
    BuildContext context,
    Pet pet,
    List<dynamic> appointments,
    PetProvider petProvider,
  ) {
    return appointments.isEmpty
        ? EmptyState(
            message: 'No appointments scheduled',
            icon: Icons.event_available,
            onActionPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddAppointmentScreen(preSelectedPetId: pet.id),
                ),
              );
            },
            actionLabel: 'Add Appointment',
          )
        : ListView.builder(
            padding: const EdgeInsets.only(top: 16, bottom: 80),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final appointment = appointments[index];
              return AppointmentCard(
                appointment: appointment,
                pet: pet,
                onTap: () {
                  // Navigate to appointment details
                },
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddAppointmentScreen(
                        appointment: appointment,
                        preSelectedPetId: pet.id,
                      ),
                    ),
                  );
                },
                onComplete: appointment.isCompleted
                    ? null
                    : () {
                        petProvider.updateAppointment(
                          appointment.copyWith(isCompleted: true),
                        );
                      },
              );
            },
          );
  }

  Widget _buildActivitiesTab(
    BuildContext context,
    Pet pet,
    List<dynamic> feedings,
    List<dynamic> activities,
    PetProvider petProvider,
  ) {
    final combinedItems = [...feedings, ...activities];
    combinedItems.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return combinedItems.isEmpty
        ? EmptyState(
            message: 'No activities or feedings recorded',
            icon: Icons.pets,
            onActionPressed: () {
              _showAddActionDialog(context);
            },
            actionLabel: 'Add Record',
          )
        : ListView.builder(
            padding: const EdgeInsets.only(top: 16, bottom: 80),
            itemCount: combinedItems.length,
            itemBuilder: (context, index) {
              final item = combinedItems[index];
              if (item.runtimeType.toString().contains('Feeding')) {
                return FeedingCard(
                  feeding: item,
                  pet: pet,
                  onTap: () {
                    // Navigate to feeding details
                  },
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddFeedingScreen(
                          feeding: item,
                          preSelectedPetId: pet.id,
                        ),
                      ),
                    );
                  },
                );
              } else {
                return ActivityCard(
                  activity: item,
                  pet: pet,
                  onTap: () {
                    // Navigate to activity details
                  },
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddActivityScreen(
                          activity: item,
                          preSelectedPetId: pet.id,
                        ),
                      ),
                    );
                  },
                );
              }
            },
          );
  }

  void _showAddActionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.event),
                  title: const Text('Add Appointment'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddAppointmentScreen(preSelectedPetId: pet.id),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.restaurant),
                  title: const Text('Add Feeding'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddFeedingScreen(preSelectedPetId: pet.id),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.directions_walk),
                  title: const Text('Add Activity'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddActivityScreen(preSelectedPetId: pet.id),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    
    if (now.day < birthDate.day) {
      months--;
    }
    
    if (months < 0) {
      years--;
      months += 12;
    }
    
    if (years > 0) {
      return years == 1 ? '1 year old' : '$years years old';
    } else {
      return months == 1 ? '1 month old' : '$months months old';
    }
  }
}