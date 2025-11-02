import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/appointment.dart';
import '../providers/pet_provider.dart';
import '../widgets/appointment_card.dart';
import '../widgets/empty_state.dart';
import 'add_appointment_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
      ),
      body: Consumer<PetProvider>(
        builder: (context, petProvider, child) {
          final appointments = petProvider.appointments;
          final pets = petProvider.pets;

          if (pets.isEmpty) {
            return EmptyState(
              icon: Icons.pets,
              message: 'Add a pet first before creating appointments',
              actionLabel: 'Add Pet',
              onActionPressed: () {
                Navigator.pop(context); // Go back to home screen
                // The home screen should have a way to add pets
              },
            );
          }

          if (appointments.isEmpty) {
            return EmptyState(
              icon: Icons.event_note,
              message: 'No appointments yet',
              actionLabel: 'Add Appointment',
              onActionPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddAppointmentScreen(),
                  ),
                );
              },
            );
          }

          // Sort appointments by date (upcoming first)
          final sortedAppointments = List<Appointment>.from(appointments)
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

          // Group appointments by completion status
          final upcomingAppointments = sortedAppointments
              .where((appointment) => !appointment.isCompleted)
              .toList();
          final completedAppointments = sortedAppointments
              .where((appointment) => appointment.isCompleted)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (upcomingAppointments.isNotEmpty) ...[  
                const Text(
                  'Upcoming',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...upcomingAppointments.map((appointment) {
                  final pet = petProvider.getPetById(appointment.petId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: AppointmentCard(
                      appointment: appointment,
                      pet: pet,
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
                    ),
                  );
                }).toList(),
                const SizedBox(height: 16),
              ],
              if (completedAppointments.isNotEmpty) ...[  
                const Text(
                  'Completed',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...completedAppointments.map((appointment) {
                  final pet = petProvider.getPetById(appointment.petId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: AppointmentCard(
                      appointment: appointment,
                      pet: pet,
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
                    ),
                  );
                }).toList(),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddAppointmentScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}