import 'package:flutter/material.dart';

class AnimalThumbnailSelector extends StatefulWidget {
  final String? selectedSpecies;
  final Function(String) onSpeciesSelected;

  const AnimalThumbnailSelector({
    Key? key,
    this.selectedSpecies,
    required this.onSpeciesSelected,
  }) : super(key: key);

  @override
  State<AnimalThumbnailSelector> createState() => _AnimalThumbnailSelectorState();
}

class _AnimalThumbnailSelectorState extends State<AnimalThumbnailSelector> {
  final List<Map<String, dynamic>> _animals = [
    {
      'name': 'Cat',
      'emoji': '🐱',
      'color': Colors.orange,
      'species': 'Cat',
    },
    {
      'name': 'Dog',
      'emoji': '🐶',
      'color': Colors.brown,
      'species': 'Dog',
    },
    {
      'name': 'Bird',
      'emoji': '🐦',
      'color': Colors.blue,
      'species': 'Bird',
    },
    {
      'name': 'Bunny',
      'emoji': '🐰',
      'color': Colors.grey,
      'species': 'Bunny',
    },
    {
      'name': 'Turtle',
      'emoji': '🐢',
      'color': Colors.green,
      'species': 'Turtle',
    },
    {
      'name': 'Hamster',
      'emoji': '🐹',
      'color': Colors.amber,
      'species': 'Hamster',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Animal Type',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
          ),
          itemCount: _animals.length,
          itemBuilder: (context, index) {
            final animal = _animals[index];
            final isSelected = widget.selectedSpecies == animal['species'];
            
            return GestureDetector(
              onTap: () {
                widget.onSpeciesSelected(animal['species']);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected 
                      ? animal['color'].withOpacity(0.2)
                      : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected 
                        ? animal['color']
                        : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: animal['color'].withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: animal['color'].withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        animal['emoji'],
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      animal['name'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected 
                            ? animal['color']
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}