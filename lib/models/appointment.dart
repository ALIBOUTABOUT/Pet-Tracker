import 'dart:convert';

class Appointment {
  final int? id;
  final int petId;
  final String title;
  final DateTime dateTime;
  final String? location;
  final String? notes;
  final bool isCompleted;

  Appointment({
    this.id,
    required this.petId,
    required this.title,
    required this.dateTime,
    this.location,
    this.notes,
    this.isCompleted = false,
  });

  Appointment copyWith({
    int? id,
    int? petId,
    String? title,
    DateTime? dateTime,
    String? location,
    String? notes,
    bool? isCompleted,
  }) {
    return Appointment(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'title': title,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'location': location,
      'notes': notes,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      petId: map['petId'],
      title: map['title'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
      location: map['location'],
      notes: map['notes'],
      isCompleted: map['isCompleted'] == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory Appointment.fromJson(String source) => Appointment.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Appointment(id: $id, petId: $petId, title: $title, dateTime: $dateTime, location: $location, notes: $notes, isCompleted: $isCompleted)';
  }
}