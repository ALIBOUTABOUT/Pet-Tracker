import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/pet.dart';
import '../providers/pet_provider.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/animal_thumbnail_selector.dart';
import 'package:intl/intl.dart';

class AddPetScreen extends StatefulWidget {
  final Pet? pet;

  const AddPetScreen({Key? key, this.pet}) : super(key: key);

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _speciesController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _birthDate = DateTime.now();
  String? _photoPath;
  bool _isEditing = false;
  
  // Added variables for emoji display
  String? selectedEmoji;
  Color? selectedColor;

  @override
  void initState() {
    super.initState();
    if (widget.pet != null) {
      _isEditing = true;
      _nameController.text = widget.pet!.name;
      _speciesController.text = widget.pet!.species;
      _breedController.text = widget.pet!.breed;
      _birthDate = widget.pet!.birthDate;
      _weightController.text = widget.pet!.weight.toString();
      _photoPath = widget.pet!.photoPath;
      if (widget.pet!.notes != null) {
        _notesController.text = widget.pet!.notes!;
      }
      // Set emoji and color for existing pet
      _updateSelectedAnimal(widget.pet!.species);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _speciesController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Added method to update emoji and color based on selected animal
  void _updateSelectedAnimal(String species) {
    Map<String, Map<String, dynamic>> animalData = {
      'Cat': {'emoji': '🐱', 'color': Colors.orange},
      'Dog': {'emoji': '🐶', 'color': Colors.brown},
      'Bird': {'emoji': '🐦', 'color': Colors.blue},
      'Bunny': {'emoji': '🐰', 'color': Colors.grey},
      'Turtle': {'emoji': '🐢', 'color': Colors.green},
      'Hamster': {'emoji': '🐹', 'color': Colors.amber},
    };
    
    if (animalData.containsKey(species)) {
      setState(() {
        selectedEmoji = animalData[species]!['emoji'];
        selectedColor = animalData[species]!['color'];
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _photoPath = image.path;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _birthDate) {
      setState(() {
        _birthDate = picked;
      });
    }
  }

  void _savePet() {
    if (_formKey.currentState!.validate() && _validateSpecies()) {
      final petProvider = Provider.of<PetProvider>(context, listen: false);

      final pet = Pet(
        id: _isEditing ? widget.pet!.id : null,
        name: _nameController.text,
        species: _speciesController.text,
        breed: _breedController.text,
        birthDate: _birthDate,
        weight: double.parse(_weightController.text),
        photoPath: _photoPath,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (_isEditing) {
        petProvider.updatePet(pet);
      } else {
        petProvider.addPet(pet);
      }

      Navigator.pop(context);
    }
  }

  bool _validateSpecies() {
    if (_speciesController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an animal type'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('MMMM d, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Pet' : 'Add Pet'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                _showDeleteConfirmationDialog();
              },
              tooltip: 'Delete Pet',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    // Modified photo area to show emoji when no photo is selected
                    _photoPath != null
                        ? CircleAvatar(
                            radius: 60,
                            backgroundImage: FileImage(File(_photoPath!)),
                          )
                        : Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: selectedColor?.withOpacity(0.2) ?? theme.colorScheme.primary.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: selectedEmoji != null
                                ? Center(
                                    child: Text(
                                      selectedEmoji!,
                                      style: const TextStyle(fontSize: 50),
                                    ),
                                  )
                                : PetAvatar(
                                    photoPath: null,
                                    size: 120,
                                    name: _nameController.text.isEmpty
                                        ? 'Pet'
                                        : _nameController.text,
                                    species: _speciesController.text.isEmpty
                                        ? 'Unknown'
                                        : _speciesController.text,
                                  ),
                          ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: selectedColor ?? theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: theme.colorScheme.onPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.pets),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            // Modified AnimalThumbnailSelector to update emoji display
            AnimalThumbnailSelector(
              selectedSpecies: _speciesController.text.isEmpty ? null : _speciesController.text,
              onSpeciesSelected: (species) {
                setState(() {
                  _speciesController.text = species;
                });
                _updateSelectedAnimal(species); // This makes the emoji appear
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _breedController,
              decoration: const InputDecoration(
                labelText: 'Breed',
                prefixIcon: Icon(Icons.pets_outlined),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a breed';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Birth Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(
                    text: dateFormat.format(_birthDate),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a birth date';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weightController,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                prefixIcon: Icon(Icons.monitor_weight),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a weight';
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
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _savePet,
              child: Text(_isEditing ? 'Update Pet' : 'Add Pet'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Pet'),
          content: Text(
            'Are you sure you want to delete ${widget.pet!.name}? This action cannot be undone.',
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
                final petProvider =
                    Provider.of<PetProvider>(context, listen: false);
                petProvider.deletePet(widget.pet!.id!);
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to previous screen
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}