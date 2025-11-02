import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_provider.dart';
import '../widgets/pet_card.dart';
import '../widgets/appointment_card.dart';
import '../widgets/feeding_card.dart';
import '../widgets/activity_card.dart';
import '../widgets/empty_state.dart';
import '../models/pet.dart';
import 'pet_profile_screen.dart';
import 'add_pet_screen.dart';
import 'add_appointment_screen.dart';
import 'add_feeding_screen.dart';
import 'add_activity_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<PetProvider>(
      builder: (context, petProvider, child) {
        final pets = petProvider.pets;
        final upcomingAppointments = petProvider.getUpcomingAppointments();
        final recentFeedings = petProvider.getRecentFeedings();
        final recentActivities = petProvider.getRecentActivities();

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF6750A4).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.chat_bubble_outline,
                      color: Color(0xFF6750A4),
                      size: 24,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => const ChatScreen(),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            const begin = Offset(1.0, 0.0);
                            const end = Offset.zero;
                            const curve = Curves.easeInOut;
                            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                            var offsetAnimation = animation.drive(tween);
                            return SlideTransition(position: offsetAnimation, child: child);
                          },
                          transitionDuration: const Duration(milliseconds: 300),
                        ),
                      );
                    },
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Pet Tracker',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6750A4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 8),
                child: FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddPetScreen(),
                      ),
                    );
                  },
                  backgroundColor: const Color(0xFF6750A4),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  child: const Icon(Icons.add, size: 24),
                ),
              ),
            ],
          ),
          body: pets.isEmpty
              ? EmptyState(
                  message: 'No pets added yet. Add your first pet to get started!',
                  icon: Icons.pets,
                  onActionPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddPetScreen(),
                      ),
                    );
                  },
                  actionLabel: 'Add Pet',
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    // Refresh data
                  },
                  child: ListView(
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    children: [
                      _buildPetsSection(context, pets),
                      _buildUpcomingAppointmentsSection(
                        context,
                        upcomingAppointments,
                        petProvider,
                      ),
                      _buildRecentFeedingsSection(
                        context,
                        recentFeedings,
                        petProvider,
                      ),
                      _buildRecentActivitiesSection(
                        context,
                        recentActivities,
                        petProvider,
                      ),
                    ],
                  ),
                ),
          floatingActionButton: pets.isEmpty
              ? null
              : Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6750A4).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton(
                    onPressed: () {
                      _showAddActionDialog(context);
                    },
                    backgroundColor: const Color(0xFF6750A4),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    child: const Icon(Icons.add, size: 28),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback? onSeeAll) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF6750A4),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onSeeAll != null)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF6750A4).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextButton(
                onPressed: onSeeAll,
                child: Text(
                  'See All',
                  style: TextStyle(
                    color: const Color(0xFF6750A4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPetsSection(BuildContext context, List<Pet> pets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'My Pets', null),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];
              return Container(
                width: MediaQuery.of(context).size.width * 0.85,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: PetCard(
                  key: ValueKey(pet.id),
                  pet: pet,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PetProfileScreen(pet: pet),
                      ),
                    );
                  },
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddPetScreen(pet: pet),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingAppointmentsSection(
    BuildContext context,
    List<dynamic> appointments,
    PetProvider petProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          'Upcoming Appointments',
          () {
            // Navigate to all appointments screen
          },
        ),
        appointments.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16.0),
                child: EmptyState(
                  message: 'No upcoming appointments',
                  icon: Icons.event_available,
                  onActionPressed: () {
                    _showAddAppointmentDialog(context);
                  },
                  actionLabel: 'Add Appointment',
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: appointments.length > 3 ? 3 : appointments.length,
                itemBuilder: (context, index) {
                  final appointment = appointments[index];
                  final pet = petProvider.getPetById(appointment.petId);
                  return AppointmentCard(
                    key: ValueKey(appointment.id),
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
                    onComplete: () {
                      petProvider.updateAppointment(
                        appointment.copyWith(isCompleted: true),
                      );
                    },
                  );
                },
              ),
      ],
    );
  }

  Widget _buildRecentFeedingsSection(
    BuildContext context,
    List<dynamic> feedings,
    PetProvider petProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          'Recent Feedings',
          () {
            // Navigate to all feedings screen
          },
        ),
        feedings.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16.0),
                child: EmptyState(
                  message: 'No feeding records',
                  icon: Icons.restaurant,
                  onActionPressed: () {
                    _showAddFeedingDialog(context);
                  },
                  actionLabel: 'Add Feeding',
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: feedings.length > 3 ? 3 : feedings.length,
                itemBuilder: (context, index) {
                  final feeding = feedings[index];
                  final pet = petProvider.getPetById(feeding.petId);
                  return FeedingCard(
                    feeding: feeding,
                    pet: pet,
                    onTap: () {
                      // Navigate to feeding details
                    },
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
                  );
                },
              ),
      ],
    );
  }

  Widget _buildRecentActivitiesSection(
    BuildContext context,
    List<dynamic> activities,
    PetProvider petProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          'Recent Activities',
          () {
            // Navigate to all activities screen
          },
        ),
        activities.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16.0),
                child: EmptyState(
                  message: 'No activity records',
                  icon: Icons.directions_walk,
                  onActionPressed: () {
                    _showAddActivityDialog(context);
                  },
                  actionLabel: 'Add Activity',
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.length > 3 ? 3 : activities.length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  final pet = petProvider.getPetById(activity.petId);
                  return ActivityCard(
                    activity: activity,
                    pet: pet,
                    onTap: () {
                      // Navigate to activity details
                    },
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddActivityScreen(
                            activity: activity,
                            preSelectedPetId: pet.id,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      ],
    );
  }

  void _showAddActionDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Add New Record',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6750A4),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildActionTile(
                    context,
                    icon: Icons.event,
                    title: 'Add Appointment',
                    subtitle: 'Schedule vet visits and checkups',
                    color: Colors.blue,
                    onTap: () {
                      Navigator.pop(context);
                      _showAddAppointmentDialog(context);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    context,
                    icon: Icons.restaurant,
                    title: 'Add Feeding',
                    subtitle: 'Record feeding times and amounts',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      _showAddFeedingDialog(context);
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    context,
                    icon: Icons.directions_walk,
                    title: 'Add Activity',
                    subtitle: 'Track exercise and playtime',
                    color: Colors.green,
                    onTap: () {
                      Navigator.pop(context);
                      _showAddActivityDialog(context);
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  void _showAddAppointmentDialog(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    if (petProvider.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a pet first'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAppointmentScreen(
          preSelectedPetId: (petProvider.selectedPet ?? petProvider.pets.first).id,
        ),
      ),
    );
  }

  void _showAddFeedingDialog(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    if (petProvider.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a pet first'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddFeedingScreen(
          preSelectedPetId: (petProvider.selectedPet ?? petProvider.pets.first).id,
        ),
      ),
    );
  }

  void _showAddActivityDialog(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    if (petProvider.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a pet first'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityScreen(
          preSelectedPetId: (petProvider.selectedPet ?? petProvider.pets.first).id,
        ),
      ),
    );
  }
}