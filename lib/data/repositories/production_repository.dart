import 'package:raj_krupa/data/models/production.dart';

class ProductionRepository {
  static final ProductionRepository _instance = ProductionRepository._internal();
  factory ProductionRepository() => _instance;
  ProductionRepository._internal();

  final List<ProductionOrder> _productionOrders = [
    // Fabric Production Orders
    ProductionOrder(
      id: '1',
      orderNumber: 'FAB-2024-001',
      type: ProductionType.fabric,
      itemName: 'Cotton Fabric Roll',
      quantity: 500,
      unit: 'meters',
      status: ProductionStatus.inProgress,
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      assignedTo: 'Fabric Manager',
      steps: [
        ProductionStep(
          id: '1-1',
          name: 'Lab Testing',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 5)),
          completionDate: DateTime.now().subtract(const Duration(days: 4)),
          assignedTo: 'Lab Technician',
          progress: 1.0,
        ),
        ProductionStep(
          id: '1-2',
          name: 'Knitting',
          status: ProductionStatus.inProgress,
          startDate: DateTime.now().subtract(const Duration(days: 4)),
          assignedTo: 'Knitting Operator',
          progress: 0.7,
        ),
        ProductionStep(
          id: '1-3',
          name: 'Dyeing',
          status: ProductionStatus.pending,
          assignedTo: 'Dyeing Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '1-4',
          name: 'Printing',
          status: ProductionStatus.pending,
          assignedTo: 'Printing Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '1-5',
          name: 'Quality Check',
          status: ProductionStatus.pending,
          assignedTo: 'Quality Inspector',
          progress: 0.0,
        ),
      ],
    ),
    ProductionOrder(
      id: '2',
      orderNumber: 'FAB-2024-002',
      type: ProductionType.fabric,
      itemName: 'Silk Fabric Roll',
      quantity: 200,
      unit: 'meters',
      status: ProductionStatus.completed,
      startDate: DateTime.now().subtract(const Duration(days: 15)),
      completionDate: DateTime.now().subtract(const Duration(days: 2)),
      assignedTo: 'Fabric Manager',
      steps: [
        ProductionStep(
          id: '2-1',
          name: 'Lab Testing',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 15)),
          completionDate: DateTime.now().subtract(const Duration(days: 14)),
          assignedTo: 'Lab Technician',
          progress: 1.0,
        ),
        ProductionStep(
          id: '2-2',
          name: 'Knitting',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 14)),
          completionDate: DateTime.now().subtract(const Duration(days: 12)),
          assignedTo: 'Knitting Operator',
          progress: 1.0,
        ),
        ProductionStep(
          id: '2-3',
          name: 'Dyeing',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 12)),
          completionDate: DateTime.now().subtract(const Duration(days: 8)),
          assignedTo: 'Dyeing Operator',
          progress: 1.0,
        ),
        ProductionStep(
          id: '2-4',
          name: 'Printing',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 8)),
          completionDate: DateTime.now().subtract(const Duration(days: 5)),
          assignedTo: 'Printing Operator',
          progress: 1.0,
        ),
        ProductionStep(
          id: '2-5',
          name: 'Quality Check',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 5)),
          completionDate: DateTime.now().subtract(const Duration(days: 2)),
          assignedTo: 'Quality Inspector',
          progress: 1.0,
        ),
      ],
    ),
    // Garment Production Orders
    ProductionOrder(
      id: '3',
      orderNumber: 'GAR-2024-001',
      type: ProductionType.garment,
      itemName: 'Cotton T-Shirt',
      quantity: 1000,
      unit: 'pieces',
      status: ProductionStatus.inProgress,
      startDate: DateTime.now().subtract(const Duration(days: 3)),
      assignedTo: 'Garment Manager',
      steps: [
        ProductionStep(
          id: '3-1',
          name: 'Design Studio',
          status: ProductionStatus.completed,
          startDate: DateTime.now().subtract(const Duration(days: 3)),
          completionDate: DateTime.now().subtract(const Duration(days: 2)),
          assignedTo: 'Design Studio',
          progress: 1.0,
        ),
        ProductionStep(
          id: '3-2',
          name: 'Cutting',
          status: ProductionStatus.inProgress,
          startDate: DateTime.now().subtract(const Duration(days: 2)),
          assignedTo: 'Cutting Operator',
          progress: 0.6,
        ),
        ProductionStep(
          id: '3-3',
          name: 'Sewing',
          status: ProductionStatus.pending,
          assignedTo: 'Sewing Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '3-4',
          name: 'Embroidery',
          status: ProductionStatus.pending,
          assignedTo: 'Embroidery Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '3-5',
          name: 'Printing',
          status: ProductionStatus.pending,
          assignedTo: 'Printing Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '3-6',
          name: 'Lab Testing',
          status: ProductionStatus.pending,
          assignedTo: 'Lab Technician',
          progress: 0.0,
        ),
      ],
    ),
    ProductionOrder(
      id: '4',
      orderNumber: 'GAR-2024-002',
      type: ProductionType.garment,
      itemName: 'Denim Jeans',
      quantity: 500,
      unit: 'pieces',
      status: ProductionStatus.pending,
      startDate: DateTime.now().add(const Duration(days: 1)),
      assignedTo: 'Garment Manager',
      steps: [
        ProductionStep(
          id: '4-1',
          name: 'Design Studio',
          status: ProductionStatus.pending,
          assignedTo: 'Design Studio',
          progress: 0.0,
        ),
        ProductionStep(
          id: '4-2',
          name: 'Cutting',
          status: ProductionStatus.pending,
          assignedTo: 'Cutting Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '4-3',
          name: 'Sewing',
          status: ProductionStatus.pending,
          assignedTo: 'Sewing Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '4-4',
          name: 'Embroidery',
          status: ProductionStatus.pending,
          assignedTo: 'Embroidery Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '4-5',
          name: 'Printing',
          status: ProductionStatus.pending,
          assignedTo: 'Printing Operator',
          progress: 0.0,
        ),
        ProductionStep(
          id: '4-6',
          name: 'Lab Testing',
          status: ProductionStatus.pending,
          assignedTo: 'Lab Technician',
          progress: 0.0,
        ),
      ],
    ),
  ];

  List<ProductionOrder> getAllProductionOrders() {
    return List.from(_productionOrders);
  }

  List<ProductionOrder> getProductionOrdersByType(ProductionType type) {
    return _productionOrders.where((order) => order.type == type).toList();
  }

  List<ProductionOrder> getProductionOrdersByStatus(ProductionStatus status) {
    return _productionOrders.where((order) => order.status == status).toList();
  }

  ProductionOrder? getProductionOrderById(String id) {
    try {
      return _productionOrders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  ProductionOrder createProductionOrder(ProductionOrder order) {
    final newOrder = order.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    _productionOrders.add(newOrder);
    return newOrder;
  }

  ProductionOrder updateProductionOrder(ProductionOrder order) {
    final index = _productionOrders.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      _productionOrders[index] = order;
      return order;
    }
    throw Exception('Production order not found');
  }

  void deleteProductionOrder(String id) {
    _productionOrders.removeWhere((order) => order.id == id);
  }

  List<ProductionOrder> searchProductionOrders(String query) {
    return _productionOrders.where((order) {
      return order.orderNumber.toLowerCase().contains(query.toLowerCase()) ||
             order.itemName.toLowerCase().contains(query.toLowerCase()) ||
             order.assignedTo.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<ProductionOrder> getProductionOrdersByAssignedTo(String assignedTo) {
    return _productionOrders.where((order) => order.assignedTo == assignedTo).toList();
  }
}
