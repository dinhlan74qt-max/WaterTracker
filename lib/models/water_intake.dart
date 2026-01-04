class WaterIntake {
  final String id;
  final DateTime dateTime;
  final int amount; // in milliliters
  final String? note;

  WaterIntake({
    required this.id,
    required this.dateTime,
    required this.amount,
    this.note,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateTime': dateTime.toIso8601String(),
      'amount': amount,
      'note': note,
    };
  }

  factory WaterIntake.fromJson(Map<String, dynamic> json) {
    return WaterIntake(
      id: json['id'],
      dateTime: DateTime.parse(json['dateTime']),
      amount: json['amount'],
      note: json['note'],
    );
  }

  WaterIntake copyWith({
    String? id,
    DateTime? dateTime,
    int? amount,
    String? note,
  }) {
    return WaterIntake(
      id: id ?? this.id,
      dateTime: dateTime ?? this.dateTime,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }
}
