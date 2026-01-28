enum GarmentProcessStage { design, cutting, sewing, embroidery, printing, laboratory }
enum GarmentStatus { inProduction, completed, sold, discontinued }

class Garment {
  final String id;
  final String garmentId;
  final String name;
  final String category;
  final String sizeRange;
  final String sourceRollNo;
  final GarmentProcessStage processStage;
  final int qty;
  final GarmentStatus status;
  final DateTime createdAt;

  Garment({
    required this.id,
    required this.garmentId,
    required this.name,
    required this.category,
    required this.sizeRange,
    required this.sourceRollNo,
    this.processStage = GarmentProcessStage.design,
    required this.qty,
    this.status = GarmentStatus.inProduction,
    required this.createdAt,
  });

  Garment copyWith({
    String? id,
    String? garmentId,
    String? name,
    String? category,
    String? sizeRange,
    String? sourceRollNo,
    GarmentProcessStage? processStage,
    int? qty,
    GarmentStatus? status,
    DateTime? createdAt,
  }) {
    return Garment(
      id: id ?? this.id,
      garmentId: garmentId ?? this.garmentId,
      name: name ?? this.name,
      category: category ?? this.category,
      sizeRange: sizeRange ?? this.sizeRange,
      sourceRollNo: sourceRollNo ?? this.sourceRollNo,
      processStage: processStage ?? this.processStage,
      qty: qty ?? this.qty,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'garmentId': garmentId,
      'name': name,
      'category': category,
      'sizeRange': sizeRange,
      'sourceRollNo': sourceRollNo,
      'processStage': processStage.name,
      'qty': qty,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Garment.fromJson(Map<String, dynamic> json) {
    return Garment(
      id: json['id'],
      garmentId: json['garmentId'],
      name: json['name'],
      category: json['category'],
      sizeRange: json['sizeRange'],
      sourceRollNo: json['sourceRollNo'],
      processStage: GarmentProcessStage.values.firstWhere((e) => e.name == json['processStage']),
      qty: json['qty'],
      status: GarmentStatus.values.firstWhere((e) => e.name == json['status']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
