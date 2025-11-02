import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../providers/pet_provider.dart';
import '../services/notification_service.dart';
import '../widgets/pet_avatar.dart';

class AddAppointmentScreen extends StatefulWidget {
  final Appointment? appointment;
  final int? preSelectedPetId;

  const AddAppointmentScreen({
    Key? key,
    this.appointment,
    this.preSelectedPetId,
  }) : super(key: key);

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  // Set default appointment time to tomorrow at 10:00 AM
  DateTime _dateTime = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day + 1, 10, 0);
  int? _selectedPetId;
  bool _isCompleted = false;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.appointment != null) {
      _isEditing = true;
      _titleController.text = widget.appointment!.title;
      _dateTime = widget.appointment!.dateTime;
      _selectedPetId = widget.appointment!.petId;
      _isCompleted = widget.appointment!.isCompleted;
      if (widget.appointment!.location != null) {
        _locationController.text = widget.appointment!.location!;
      }
      if (widget.appointment!.notes != null) {
        _notesController.text = widget.appointment!.notes!;
      }
    } else if (widget.preSelectedPetId != null) {
      _selectedPetId = widget.preSelectedPetId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    // For editing existing appointments, allow selecting dates from the past
    // For new appointments, only allow future dates
    DateTime firstDate = _isEditing ? DateTime(2000) : DateTime.now();
    
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _dateTime.isBefore(DateTime.now()) && !_isEditing ? DateTime.now() : _dateTime,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)), // Allow up to 5 years in the future
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dateTime),
      );

      if (pickedTime != null) {
        setState(() {
          _dateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _saveAppointment() async {
    // First check if a pet is selected
    if (_selectedPetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pet')),
      );
      return;
    }
    
    // Then validate the form
    if (_formKey.currentState!.validate()) {
      // Show loading indicator
      setState(() {
        _isLoading = true;
      });
      
      try {
        final petProvider = Provider.of<PetProvider>(context, listen: false);

        final appointment = Appointment(
          id: _isEditing ? widget.appointment!.id : null,
          petId: _selectedPetId!,
          title: _titleController.text.trim(),
          dateTime: _dateTime,
          location: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          notes:
              _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          isCompleted: _isCompleted,
        );

        if (_isEditing) {
          await petProvider.updateAppointment(appointment);
          // Show success message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Appointment updated successfully')),
            );
          }
        } else {
          await petProvider.addAppointment(appointment);
          
          // Schedule notification for the appointment
          try {
            final notificationService = Provider.of<NotificationService>(context, listen: false);
            final pet = petProvider.pets.firstWhere((p) => p.id == _selectedPetId);
            
            // Schedule notification 1 hour before appointment
            final reminderTime = _dateTime.subtract(const Duration(hours: 1));
            
            if (reminderTime.isAfter(DateTime.now())) {
              await notificationService.scheduleNotification(
                id: appointment.id ?? DateTime.now().millisecondsSinceEpoch,
                title: 'Appointment Reminder',
                body: '${appointment.title} for ${pet.name} in 1 hour',
                scheduledDate: reminderTime,
              );
            }
          } catch (e) {
            // Notification scheduling failed, but don't fail the appointment save
            if (kDebugMode) {
              print('Failed to schedule notification: $e');
            }
          }
          
          // Show success message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Appointment added successfully')),
            );
          }
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      } finally {
        // Hide loading indicator if the widget is still mounted
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      // Show validation errors
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix the errors in the form')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);
    final pets = petProvider.pets;
    final dateFormat = DateFormat('MMMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Appointment' : 'Add Appointment'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                _showDeleteConfirmationDialog();
              },
              tooltip: 'Delete Appointment',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            if (pets.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'Please add a pet first before creating an appointment',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Pet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 110,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    ),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: pets.length,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      itemBuilder: (context, index) {
                        final pet = pets[index];
                        final isSelected = pet.id == _selectedPetId;
                        return Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              setState(() {
                                _selectedPetId = pet.id;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: isSelected ? BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                              ) : null,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Stack(
                                    children: [
                                      PetAvatar(
                                        photoPath: pet.photoPath,
                                        name: pet.name,
                                        species: pet.species,
                                        size: 60,
                                      ),
                                      if (isSelected)
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check,
                                              size: 16,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    pet.name,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                prefixIcon: Icon(Icons.event, color: Theme.of(context).colorScheme.primary),
                border: const UnderlineInputBorder(),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _selectDateTime(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date & Time',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${dateFormat.format(_dateTime)} at ${timeFormat.format(_dateTime)}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: InputDecoration(
                labelText: 'Location (optional)',
                prefixIcon: Icon(Icons.location_on, color: Theme.of(context).colorScheme.primary),
                border: const UnderlineInputBorder(),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note, color: Theme.of(context).colorScheme.primary),
                alignLabelWithHint: true,
                border: const UnderlineInputBorder(),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                ),
              ),
              maxLines: 3,
            ),
            if (_isEditing) ...[  
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Mark as completed'),
                value: _isCompleted,
                onChanged: (value) {
                  setState(() {
                    _isCompleted = value;
                  });
                },
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _isLoading || pets.isEmpty ? null : _saveAppointment,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      _isEditing ? 'Update Appointment' : 'Add Appointment',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        bool isDeleting = false;
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Delete Appointment'),
              content: const Text(
                'Are you sure you want to delete this appointment? This action cannot be undone.',
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: isDeleting ? null : () async {
                    // Set loading state
                    setDialogState(() {
                      isDeleting = true;
                    });
                    
                    try {
                      final petProvider =
                          Provider.of<PetProvider>(context, listen: false);
                      await petProvider.deleteAppointment(widget.appointment!.id!);
                      
                      if (mounted) {
                        Navigator.pop(dialogContext); // Close dialog
                        Navigator.pop(context); // Go back to previous screen
                        
                        // Show a snackbar confirmation
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Appointment deleted'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    } catch (e) {
                      // Reset loading state
                      setDialogState(() {
                        isDeleting = false;
                      });
                      
                      // Show error message
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: ${e.toString()}')),
                        );
                      }
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: isDeleting 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Delete'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}