import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/feeding.dart';
import '../providers/pet_provider.dart';
import '../services/notification_service.dart';
import '../widgets/pet_avatar.dart';

class AddFeedingScreen extends StatefulWidget {
  final Feeding? feeding;
  final int? preSelectedPetId;

  const AddFeedingScreen({
    Key? key,
    this.feeding,
    this.preSelectedPetId,
  }) : super(key: key);

  @override
  State<AddFeedingScreen> createState() => _AddFeedingScreenState();
}

class _AddFeedingScreenState extends State<AddFeedingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _foodTypeController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _dateTime = DateTime.now();
  int? _selectedPetId;
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.feeding != null) {
      _isEditing = true;
      _amountController.text = widget.feeding!.amount.toString();
      _foodTypeController.text = widget.feeding!.foodType;
      _dateTime = widget.feeding!.dateTime;
      _selectedPetId = widget.feeding!.petId;
      if (widget.feeding!.notes != null) {
        _notesController.text = widget.feeding!.notes!;
      }
    } else if (widget.preSelectedPetId != null) {
      _selectedPetId = widget.preSelectedPetId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _foodTypeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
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

  Future<void> _saveFeeding() async {
    // First check if a pet is selected
    if (_selectedPetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pet')),
      );
      return;
    }
    
    // Then validate the form
    if (_formKey.currentState!.validate()) {
      // Set loading state
      setState(() {
        _isLoading = true;
      });
      
      try {
        final petProvider = Provider.of<PetProvider>(context, listen: false);

        final feeding = Feeding(
          id: _isEditing ? widget.feeding!.id : null,
          petId: _selectedPetId!,
          dateTime: _dateTime,
          amount: double.parse(_amountController.text.trim()),
          foodType: _foodTypeController.text.trim(),
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );

        if (_isEditing) {
          await petProvider.updateFeeding(feeding);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Feeding updated successfully')),
            );
          }
        } else {
          await petProvider.addFeeding(feeding);
          
          // Schedule daily feeding reminder if this is a regular feeding time
          try {
            final notificationService = Provider.of<NotificationService>(context, listen: false);
            final pet = petProvider.pets.firstWhere((p) => p.id == _selectedPetId);
            
            // Schedule a daily reminder for this feeding time
            final feedingTime = Time(hour: _dateTime.hour, minute: _dateTime.minute);
            await notificationService.scheduleDailyNotification(
              id: 1000 + _selectedPetId!, // Unique ID for this pet's feeding
              title: 'Feeding Time!',
              body: 'Time to feed ${pet.name} - ${feeding.foodType}',
              scheduledTime: feedingTime,
            );
          } catch (e) {
            // Notification scheduling failed, but don't fail the feeding save
            if (kDebugMode) {
              print('Failed to schedule feeding notification: $e');
            }
          }
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Feeding added successfully')),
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
        // Reset loading state if the widget is still mounted
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      // Form validation failed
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

    // Common food types for quick selection
    final List<String> commonFoodTypes = [
      'Dry Food',
      'Wet Food',
      'Treats',
      'Raw Food',
      'Homemade',
      'Prescription Diet',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Feeding' : 'Add Feeding'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                _showDeleteConfirmationDialog();
              },
              tooltip: 'Delete Feeding',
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
                    'Please add a pet first before logging a feeding',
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
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: pets.length,
                      itemBuilder: (context, index) {
                        final pet = pets[index];
                        final isSelected = pet.id == _selectedPetId;
                        return Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPetId = pet.id;
                              });
                            },
                            child: Column(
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
                        );
                      },
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _selectDateTime(context),
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Date & Time',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(
                    text:
                        '${dateFormat.format(_dateTime)} at ${timeFormat.format(_dateTime)}',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a date and time';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount (cups/grams)',
                prefixIcon: Icon(Icons.restaurant),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an amount';
                }
                try {
                  double.parse(value);
                } catch (e) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _foodTypeController,
              decoration: const InputDecoration(
                labelText: 'Food Type',
                prefixIcon: Icon(Icons.food_bank),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a food type';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: commonFoodTypes.map((type) {
                return Chip(
                  label: Text(type),
                  onDeleted: () {
                    setState(() {
                      _foodTypeController.text = type;
                    });
                  },
                  deleteIcon: const Icon(Icons.add, size: 18),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _isLoading || pets.isEmpty ? null : _saveFeeding,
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
                      _isEditing ? 'Update Feeding' : 'Add Feeding',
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
              title: const Text('Delete Feeding Record'),
              content: const Text(
                'Are you sure you want to delete this feeding record? This action cannot be undone.',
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
                      await petProvider.deleteFeeding(widget.feeding!.id!);
                      
                      if (mounted) {
                        Navigator.pop(dialogContext); // Close dialog
                        Navigator.pop(context); // Go back to previous screen
                        
                        // Show a snackbar confirmation
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Feeding record deleted'),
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