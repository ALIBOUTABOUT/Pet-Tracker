import 'dart:convert';

class Feeding {
  final int? id;
  final int petId;
  final DateTime dateTime;
  final double amount;
  final String foodType;
  final String? notes;

  Feeding({
    this.id,
    required this.petId,
    required this.dateTime,
    required this.amount,
    required this.foodType,
    this.notes,
  });

  Feeding copyWith({
    int? id,
    int? petId,
    DateTime? dateTime,
    double? amount,
    String? foodType,
    String? notes,
  }) {
    return Feeding(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      dateTime: dateTime ?? this.dateTime,
      amount: amount ?? this.amount,
      foodType: foodType ?? this.foodType,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'petId': petId,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'amount': amount,
      'foodType': foodType,
      'notes': notes,
    };
  }

  factory Feeding.fromMap(Map<String, dynamic> map) {
    return Feeding(
      id: map['id'],
      petId: map['petId'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime']),
      amount: map['amount'],
      foodType: map['foodType'],
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Feeding.fromJson(String source) => Feeding.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Feeding(id: $id, petId: $petId, dateTime: $dateTime, amount: $amount, foodType: $foodType, notes: $notes)';
  }
}