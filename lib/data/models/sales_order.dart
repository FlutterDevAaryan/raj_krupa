class SalesOrderItem {
  final String id;
  final String itemId;
  final String itemName;
  final String itemType; // 'fabric' or 'garment'
  final int quantity;
  final double unitPrice;
  final String? linkedRollNo;

  SalesOrderItem({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.itemType,
    required this.quantity,
    required this.unitPrice,
    this.linkedRollNo,
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'itemType': itemType,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'linkedRollNo': linkedRollNo,
    };
  }

  factory SalesOrderItem.fromJson(Map<String, dynamic> json) {
    return SalesOrderItem(
      id: json['id'],
      itemId: json['itemId'],
      itemName: json['itemName'],
      itemType: json['itemType'],
      quantity: json['quantity'],
      unitPrice: json['unitPrice'].toDouble(),
      linkedRollNo: json['linkedRollNo'],
    );
  }
}

class SalesOrder {
  final String id;
  final String soNo;
  final DateTime date;
  final String customer;
  final List<SalesOrderItem> items;
  final DateTime createdAt;
  final String status;

  SalesOrder({
    required this.id,
    required this.soNo,
    required this.date,
    required this.customer,
    required this.items,
    required this.createdAt,
    required this.status,
  });

  double get total => items.fold(0, (sum, item) => sum + item.total);

  SalesOrder copyWith({
    String? id,
    String? soNo,
    DateTime? date,
    String? customer,
    List<SalesOrderItem>? items,
    DateTime? createdAt,
    String? status,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      soNo: soNo ?? this.soNo,
      date: date ?? this.date,
      customer: customer ?? this.customer,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'soNo': soNo,
      'date': date.toIso8601String(),
      'customer': customer,
      'items': items.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    return SalesOrder(
      id: json['id'],
      soNo: json['soNo'],
      date: DateTime.parse(json['date']),
      customer: json['customer'],
      items: (json['items'] as List)
          .map((item) => SalesOrderItem.fromJson(item))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      status: json['status'],
    );
  }
}
