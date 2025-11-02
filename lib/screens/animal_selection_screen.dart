import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AnimalSelectionScreen extends StatefulWidget {
  @override
  _AnimalSelectionScreenState createState() => _AnimalSelectionScreenState();
}

class _AnimalSelectionScreenState extends State<AnimalSelectionScreen> {
  String? selectedAnimal;
  IconData? selectedIcon;
  Color? selectedColor;

  // Animal data with their respective icons and colors
  final Map<String, Map<String, dynamic>> animalData = {
    'Cat': {'icon': FontAwesomeIcons.cat, 'color': Colors.orange},
    'Dog': {'icon': FontAwesomeIcons.dog, 'color': Colors.brown},
    'Bird': {'icon': FontAwesomeIcons.dove, 'color': Colors.blue},
    'Bunny': {'icon': FontAwesomeIcons.carrot, 'color': Colors.grey},
    'Turtle': {'icon': FontAwesomeIcons.shieldAlt, 'color': Colors.green},
    'Hamster': {'icon': FontAwesomeIcons.mouse, 'color': Colors.yellow},
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Animal Type'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Animal Type',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            // Selected Animal Display Section
            if (selectedAnimal != null) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                margin: EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: selectedColor!.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selectedColor!,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Selected Animal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: selectedColor,
                      ),
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: selectedColor!.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: FaIcon(
                        selectedIcon!,
                        size: 60,
                        color: selectedColor,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      selectedAnimal!,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: selectedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Animal Selection Grid
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: animalData.entries.map((entry) {
                return _buildAnimalCard(
                  entry.key,
                  entry.value['icon'],
                  entry.value['color'],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimalCard(String animalName, IconData icon, Color color) {
    bool isSelected = selectedAnimal == animalName;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedAnimal = animalName;
          selectedIcon = icon;
          selectedColor = color;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              icon,
              size: 40,
              color: color,
            ),
            SizedBox(height: 8),
            Text(
              animalName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}