class Purchase {
  final String id;
  final String purchaseOrderNumber;
  final String itemName;
  final String supplierName;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double totalAmount;
  final String status;
  final DateTime orderDate;
  final DateTime? expectedDeliveryDate;
  final DateTime? actualDeliveryDate;
  final String notes;

  Purchase({
    required this.id,
    required this.purchaseOrderNumber,
    required this.itemName,
    required this.supplierName,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    this.expectedDeliveryDate,
    this.actualDeliveryDate,
    this.notes = '',
  });

  Purchase copyWith({
    String? id,
    String? purchaseOrderNumber,
    String? itemName,
    String? supplierName,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? totalAmount,
    String? status,
    DateTime? orderDate,
    DateTime? expectedDeliveryDate,
    DateTime? actualDeliveryDate,
    String? notes,
  }) {
    return Purchase(
      id: id ?? this.id,
      purchaseOrderNumber: purchaseOrderNumber ?? this.purchaseOrderNumber,
      itemName: itemName ?? this.itemName,
      supplierName: supplierName ?? this.supplierName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      orderDate: orderDate ?? this.orderDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      actualDeliveryDate: actualDeliveryDate ?? this.actualDeliveryDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'purchaseOrderNumber': purchaseOrderNumber,
      'itemName': itemName,
      'supplierName': supplierName,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
      'totalAmount': totalAmount,
      'status': status,
      'orderDate': orderDate.toIso8601String(),
      'expectedDeliveryDate': expectedDeliveryDate?.toIso8601String(),
      'actualDeliveryDate': actualDeliveryDate?.toIso8601String(),
      'notes': notes,
    };
  }

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      id: json['id'],
      purchaseOrderNumber: json['purchaseOrderNumber'],
      itemName: json['itemName'],
      supplierName: json['supplierName'],
      quantity: json['quantity'].toDouble(),
      unit: json['unit'],
      unitPrice: json['unitPrice'].toDouble(),
      totalAmount: json['totalAmount'].toDouble(),
      status: json['status'],
      orderDate: DateTime.parse(json['orderDate']),
      expectedDeliveryDate: json['expectedDeliveryDate'] != null 
          ? DateTime.parse(json['expectedDeliveryDate']) 
          : null,
      actualDeliveryDate: json['actualDeliveryDate'] != null 
          ? DateTime.parse(json['actualDeliveryDate']) 
          : null,
      notes: json['notes'] ?? '',
    );
  }
}
