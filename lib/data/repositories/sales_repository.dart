import '../models/sales_order.dart';

class SalesRepository {
  static final SalesRepository _instance = SalesRepository._internal();
  factory SalesRepository() => _instance;
  SalesRepository._internal();

  final List<SalesOrder> _salesOrders = [
    SalesOrder(
      id: '1',
      status: 'pending',
      soNo: 'SO001',
      date: DateTime.now().subtract(const Duration(days: 5)),
      customer: 'Fashion House Ltd.',
      items: [
        SalesOrderItem(
          id: '1',
          itemId: 'GM001',
          itemName: 'Classic Cotton Shirt',
          itemType: 'garment',
          quantity: 25,
          unitPrice: 45.0,
          linkedRollNo: 'RK001',
        ),
        SalesOrderItem(
          id: '2',
          itemId: 'RK001',
          itemName: 'Navy Blue Fabric',
          itemType: 'fabric',
          quantity: 10,
          unitPrice: 35.0,
          linkedRollNo: 'RK001',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    SalesOrder(
      id: '2',
      status: 'pending',
      soNo: 'SO002',
      date: DateTime.now().subtract(const Duration(days: 3)),
      customer: 'Trendy Boutique',
      items: [
        SalesOrderItem(
          id: '3',
          itemId: 'GM002',
          itemName: 'Premium Denim Jeans',
          itemType: 'garment',
          quantity: 30,
          unitPrice: 65.0,
          linkedRollNo: 'RK002',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    SalesOrder(
      id: '3',
      status: 'pending',
      soNo: 'SO003',
      date: DateTime.now().subtract(const Duration(days: 1)),
      customer: 'Luxury Textiles',
      items: [
        SalesOrderItem(
          id: '4',
          itemId: 'GM003',
          itemName: 'Silk Evening Dress',
          itemType: 'garment',
          quantity: 15,
          unitPrice: 120.0,
          linkedRollNo: 'RK003',
        ),
        SalesOrderItem(
          id: '5',
          itemId: 'RK003',
          itemName: 'Crimson Red Fabric',
          itemType: 'fabric',
          quantity: 5,
          unitPrice: 45.0,
          linkedRollNo: 'RK003',
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    SalesOrder(
      id: '4',
      status: 'pending',
      soNo: 'SO004',
      date: DateTime.now(),
      customer: 'Corporate Wear Inc.',
      items: [
        SalesOrderItem(
          id: '6',
          itemId: 'GM006',
          itemName: 'Formal Business Suit',
          itemType: 'garment',
          quantity: 10,
          unitPrice: 180.0,
          linkedRollNo: 'RK006',
        ),
      ],
      createdAt: DateTime.now(),
    ),
  ];

  List<SalesOrder> getAllSalesOrders() => List.from(_salesOrders);

  SalesOrder? getSalesOrderById(String id) {
    try {
      return _salesOrders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  SalesOrder? getSalesOrderBySoNo(String soNo) {
    try {
      return _salesOrders.firstWhere((order) => order.soNo == soNo);
    } catch (e) {
      return null;
    }
  }

  List<SalesOrder> getSalesOrdersByDateRange(DateTime start, DateTime end) {
    return _salesOrders.where((order) => 
      order.date.isAfter(start.subtract(const Duration(days: 1))) &&
      order.date.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  List<SalesOrder> getSalesOrdersByCustomer(String customer) {
    return _salesOrders.where((order) => 
      order.customer.toLowerCase().contains(customer.toLowerCase())
    ).toList();
  }

  Future<void> addSalesOrder(SalesOrder salesOrder) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _salesOrders.add(salesOrder);
  }

  Future<void> updateSalesOrder(SalesOrder salesOrder) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _salesOrders.indexWhere((order) => order.id == salesOrder.id);
    if (index != -1) {
      _salesOrders[index] = salesOrder;
    }
  }

  Future<void> deleteSalesOrder(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _salesOrders.removeWhere((order) => order.id == id);
  }

  int getTotalSalesOrders() => _salesOrders.length;
  
  double getTotalSalesValue() {
    return _salesOrders.fold(0, (sum, order) => sum + order.total);
  }

  double getSalesValueByDateRange(DateTime start, DateTime end) {
    return getSalesOrdersByDateRange(start, end)
        .fold(0, (sum, order) => sum + order.total);
  }

  Map<String, double> getCustomerSalesDistribution() {
    final Map<String, double> distribution = {};
    for (final order in _salesOrders) {
      distribution[order.customer] = (distribution[order.customer] ?? 0) + order.total;
    }
    return distribution;
  }

  Map<String, int> getItemTypeDistribution() {
    final Map<String, int> distribution = {};
    for (final order in _salesOrders) {
      for (final item in order.items) {
        distribution[item.itemType] = (distribution[item.itemType] ?? 0) + item.quantity;
      }
    }
    return distribution;
  }
}
