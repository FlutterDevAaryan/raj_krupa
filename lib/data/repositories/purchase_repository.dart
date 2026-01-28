import 'package:raj_krupa/data/models/purchase.dart';

class PurchaseRepository {
  static final PurchaseRepository _instance = PurchaseRepository._internal();
  factory PurchaseRepository() => _instance;
  PurchaseRepository._internal();

  final List<Purchase> _purchases = [
    Purchase(
      id: '1',
      purchaseOrderNumber: 'PO-2024-001',
      itemName: 'Cotton Fabric',
      supplierName: 'ABC Textiles Ltd.',
      quantity: 500,
      unit: 'meters',
      unitPrice: 45.0,
      totalAmount: 22500.0,
      status: 'Approved',
      orderDate: DateTime.now().subtract(const Duration(days: 5)),
      expectedDeliveryDate: DateTime.now().add(const Duration(days: 10)),
    ),
    Purchase(
      id: '2',
      purchaseOrderNumber: 'PO-2024-002',
      itemName: 'Silk Fabric',
      supplierName: 'XYZ Fabrics Co.',
      quantity: 200,
      unit: 'meters',
      unitPrice: 120.0,
      totalAmount: 24000.0,
      status: 'Ordered',
      orderDate: DateTime.now().subtract(const Duration(days: 3)),
      expectedDeliveryDate: DateTime.now().add(const Duration(days: 7)),
    ),
    Purchase(
      id: '3',
      purchaseOrderNumber: 'PO-2024-003',
      itemName: 'Zippers',
      supplierName: 'Fastener Solutions',
      quantity: 1000,
      unit: 'pieces',
      unitPrice: 2.5,
      totalAmount: 2500.0,
      status: 'Received',
      orderDate: DateTime.now().subtract(const Duration(days: 10)),
      actualDeliveryDate: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Purchase(
      id: '4',
      purchaseOrderNumber: 'PO-2024-004',
      itemName: 'Buttons',
      supplierName: 'Button World',
      quantity: 5000,
      unit: 'pieces',
      unitPrice: 0.5,
      totalAmount: 2500.0,
      status: 'Pending',
      orderDate: DateTime.now().subtract(const Duration(days: 1)),
      expectedDeliveryDate: DateTime.now().add(const Duration(days: 14)),
    ),
    Purchase(
      id: '5',
      purchaseOrderNumber: 'PO-2024-005',
      itemName: 'Thread',
      supplierName: 'Thread Master',
      quantity: 100,
      unit: 'spools',
      unitPrice: 15.0,
      totalAmount: 1500.0,
      status: 'Cancelled',
      orderDate: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  List<Purchase> getAllPurchases() {
    return List.from(_purchases);
  }

  Purchase? getPurchaseById(String id) {
    try {
      return _purchases.firstWhere((purchase) => purchase.id == id);
    } catch (e) {
      return null;
    }
  }

  Purchase createPurchase(Purchase purchase) {
    final newPurchase = purchase.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    _purchases.add(newPurchase);
    return newPurchase;
  }

  Purchase updatePurchase(Purchase purchase) {
    final index = _purchases.indexWhere((p) => p.id == purchase.id);
    if (index != -1) {
      _purchases[index] = purchase;
      return purchase;
    }
    throw Exception('Purchase not found');
  }

  void deletePurchase(String id) {
    _purchases.removeWhere((purchase) => purchase.id == id);
  }

  List<Purchase> getPurchasesByStatus(String status) {
    return _purchases.where((purchase) => purchase.status == status).toList();
  }

  List<Purchase> searchPurchases(String query) {
    return _purchases.where((purchase) {
      return purchase.purchaseOrderNumber.toLowerCase().contains(query.toLowerCase()) ||
             purchase.itemName.toLowerCase().contains(query.toLowerCase()) ||
             purchase.supplierName.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}
