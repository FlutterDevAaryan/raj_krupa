enum WastageModule { fabric, garment }

class Wastage {
  final String id;
  final DateTime date;
  final WastageModule module;
  final String reason;
  final double approxKg;
  final int units;
  final String notes;
  final DateTime createdAt;

  Wastage({
    required this.id,
    required this.date,
    required this.module,
    required this.reason,
    this.approxKg = 0,
    this.units = 0,
    required this.notes,
    required this.createdAt,
  });

  Wastage copyWith({
    String? id,
    DateTime? date,
    WastageModule? module,
    String? reason,
    double? approxKg,
    int? units,
    String? notes,
    DateTime? createdAt,
  }) {
    return Wastage(
      id: id ?? this.id,
      date: date ?? this.date,
      module: module ?? this.module,
      reason: reason ?? this.reason,
      approxKg: approxKg ?? this.approxKg,
      units: units ?? this.units,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'module': module.name,
      'reason': reason,
      'approxKg': approxKg,
      'units': units,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Wastage.fromJson(Map<String, dynamic> json) {
    return Wastage(
      id: json['id'],
      date: DateTime.parse(json['date']),
      module: WastageModule.values.firstWhere((e) => e.name == json['module']),
      reason: json['reason'],
      approxKg: json['approxKg'].toDouble(),
      units: json['units'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
