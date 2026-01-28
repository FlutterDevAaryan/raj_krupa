enum ProductionType { fabric, garment }

enum ProductionStatus { 
  pending, 
  inProgress, 
  completed, 
  onHold, 
  cancelled 
}

enum FabricProcess { lab, knitting, dyeing, printing, quality }
enum GarmentProcess { designStudio, cutting, sewing, embroidery, printing, lab }

class ProductionOrder {
  final String id;
  final String orderNumber;
  final ProductionType type;
  final String itemName;
  final double quantity;
  final String unit;
  final ProductionStatus status;
  final DateTime startDate;
  final DateTime? completionDate;
  final String assignedTo;
  final List<ProductionStep> steps;
  final String notes;

  ProductionOrder({
    required this.id,
    required this.orderNumber,
    required this.type,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.status,
    required this.startDate,
    this.completionDate,
    required this.assignedTo,
    required this.steps,
    this.notes = '',
  });

  ProductionOrder copyWith({
    String? id,
    String? orderNumber,
    ProductionType? type,
    String? itemName,
    double? quantity,
    String? unit,
    ProductionStatus? status,
    DateTime? startDate,
    DateTime? completionDate,
    String? assignedTo,
    List<ProductionStep>? steps,
    String? notes,
  }) {
    return ProductionOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      type: type ?? this.type,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      completionDate: completionDate ?? this.completionDate,
      assignedTo: assignedTo ?? this.assignedTo,
      steps: steps ?? this.steps,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderNumber': orderNumber,
      'type': type.name,
      'itemName': itemName,
      'quantity': quantity,
      'unit': unit,
      'status': status.name,
      'startDate': startDate.toIso8601String(),
      'completionDate': completionDate?.toIso8601String(),
      'assignedTo': assignedTo,
      'steps': steps.map((step) => step.toJson()).toList(),
      'notes': notes,
    };
  }

  factory ProductionOrder.fromJson(Map<String, dynamic> json) {
    return ProductionOrder(
      id: json['id'],
      orderNumber: json['orderNumber'],
      type: ProductionType.values.firstWhere((e) => e.name == json['type']),
      itemName: json['itemName'],
      quantity: json['quantity'].toDouble(),
      unit: json['unit'],
      status: ProductionStatus.values.firstWhere((e) => e.name == json['status']),
      startDate: DateTime.parse(json['startDate']),
      completionDate: json['completionDate'] != null 
          ? DateTime.parse(json['completionDate']) 
          : null,
      assignedTo: json['assignedTo'],
      steps: (json['steps'] as List)
          .map((step) => ProductionStep.fromJson(step))
          .toList(),
      notes: json['notes'] ?? '',
    );
  }
}

class ProductionStep {
  final String id;
  final String name;
  final ProductionStatus status;
  final DateTime? startDate;
  final DateTime? completionDate;
  final String? assignedTo;
  final String? notes;
  final double? progress; // 0.0 to 1.0

  ProductionStep({
    required this.id,
    required this.name,
    required this.status,
    this.startDate,
    this.completionDate,
    this.assignedTo,
    this.notes,
    this.progress,
  });

  ProductionStep copyWith({
    String? id,
    String? name,
    ProductionStatus? status,
    DateTime? startDate,
    DateTime? completionDate,
    String? assignedTo,
    String? notes,
    double? progress,
  }) {
    return ProductionStep(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      completionDate: completionDate ?? this.completionDate,
      assignedTo: assignedTo ?? this.assignedTo,
      notes: notes ?? this.notes,
      progress: progress ?? this.progress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status.name,
      'startDate': startDate?.toIso8601String(),
      'completionDate': completionDate?.toIso8601String(),
      'assignedTo': assignedTo,
      'notes': notes,
      'progress': progress,
    };
  }

  factory ProductionStep.fromJson(Map<String, dynamic> json) {
    return ProductionStep(
      id: json['id'],
      name: json['name'],
      status: ProductionStatus.values.firstWhere((e) => e.name == json['status']),
      startDate: json['startDate'] != null 
          ? DateTime.parse(json['startDate']) 
          : null,
      completionDate: json['completionDate'] != null 
          ? DateTime.parse(json['completionDate']) 
          : null,
      assignedTo: json['assignedTo'],
      notes: json['notes'],
      progress: json['progress']?.toDouble(),
    );
  }
}
