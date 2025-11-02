import 'dart:convert';

enum ActivityType {
  walk,
  play,
  training,
  grooming,
  other
}

class Activity {
  final int? id;
  final int petId;
  final ActivityType type;
  final DateTime dateTime;
  final int durationMinutes;
  final String? notes;

  Activity({
    this.id,
    required this.petId,
    required this.type,
    required this.dateTime,
    required this.durationMinutes,
    this.notes,
  });

  Activity copyWith({
    int? id,
    int? petId,
    ActivityType? type,
    DateTime? dateTime,
    int? durationMinutes,
    String? notes,
  }) {
    return Activity(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      type: type ?? this.type,
      dateTime: dateTime ?? this.dateTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'type': type.index,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'durationMinutes': durationMinutes,
      'notes': notes,
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'],
      petId: map['petId'],
      type: ActivityType.values[map['type']],
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
      durationMinutes: map['durationMinutes'],
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Activity.fromJson(String source) => Activity.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Activity(id: $id, petId: $petId, type: $type, dateTime: $dateTime, durationMinutes: $durationMinutes, notes: $notes)';
  }

  String get typeString {
    switch (type) {
      case ActivityType.walk:
        return 'Walk';
      case ActivityType.play:
        return 'Play';
      case ActivityType.training:
        return 'Training';
      case ActivityType.grooming:
        return 'Grooming';
      case ActivityType.other:
        return 'Other';
    }
  }
}