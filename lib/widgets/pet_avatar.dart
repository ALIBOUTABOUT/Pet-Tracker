import 'dart:io';
import 'package:flutter/material.dart';

class PetAvatar extends StatelessWidget {
  final String? photoPath;
  final double size;
  final VoidCallback? onTap;
  final String name;
  final String species;

  const PetAvatar({
    Key? key,
    this.photoPath,
    required this.size,
    this.onTap,
    required this.name,
    required this.species,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getColorForSpecies(species),
              _getColorForSpecies(species).withValues(alpha: 0.8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: _getColorForSpecies(species).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: photoPath != null && photoPath!.isNotEmpty
            ? ClipOval(
                child: Image.file(
                  File(photoPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildFallbackAvatar();
                  },
                ),
              )
            : _buildFallbackAvatar(),
      ),
    );
  }

  Widget _buildFallbackAvatar() {
    return Center(
      child: Icon(
        _getIconForSpecies(species),
        color: Colors.white,
        size: size * 0.5,
      ),
    );
  }

  IconData _getIconForSpecies(String species) {
    switch (species.toLowerCase()) {
      case 'dog':
      case 'cat':
      case 'bunny':
      case 'hamster':
        return Icons.pets;
      case 'bird':
        return Icons.flutter_dash;
      case 'turtle':
        return Icons.pets;
      default:
        return Icons.pets;
    }
  }

  Color _getColorForSpecies(String species) {
    switch (species.toLowerCase()) {
      case 'dog':
        return Colors.brown;
      case 'cat':
        return Colors.orange;
      case 'bird':
        return Colors.blue;
      case 'bunny':
        return Colors.grey;
      case 'turtle':
        return Colors.green;
      case 'hamster':
        return Colors.amber;
      case 'fish':
        return Colors.lightBlue;
      case 'rabbit':
        return Colors.brown;
      default:
        return Colors.purple;
    }
  }
}