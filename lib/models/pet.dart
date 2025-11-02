import 'dart:convert';

class Pet {
  final int? id;
  final String name;
  final String species;
  final String breed;
  final DateTime birthDate;
  final double weight;
  final String? photoPath;
  final String? notes;

  Pet({
    this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.birthDate,
    required this.weight,
    this.photoPath,
    this.notes,
  });

  Pet copyWith({
    int? id,
    String? name,
    String? species,
    String? breed,
    DateTime? birthDate,
    double? weight,
    String? photoPath,
    String? notes,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      birthDate: birthDate ?? this.birthDate,
      weight: weight ?? this.weight,
      photoPath: photoPath ?? this.photoPath,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'breed': breed,
      'birthDate': birthDate.millisecondsSinceEpoch,
      'weight': weight,
      'photoPath': photoPath,
      'notes': notes,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      id: map['id'],
      name: map['name'],
      species: map['species'],
      breed: map['breed'],
      birthDate: DateTime.fromMillisecondsSinceEpoch(map['birthDate']),
      weight: map['weight'],
      photoPath: map['photoPath'],
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Pet.fromJson(String source) => Pet.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Pet(id: $id, name: $name, species: $species, breed: $breed, birthDate: $birthDate, weight: $weight, photoPath: $photoPath, notes: $notes)';
  }
}