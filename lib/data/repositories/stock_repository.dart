class StockItem {
  final String id;
  final String itemId;
  final String itemName;
  final String itemType; // 'fabric' or 'garment'
  final int quantity;
  final String? linkedRollNo;
  final DateTime lastUpdated;

  StockItem({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.itemType,
    required this.quantity,
    this.linkedRollNo,
    required this.lastUpdated,
  });

  StockItem copyWith({
    String? id,
    String? itemId,
    String? itemName,
    String? itemType,
    int? quantity,
    String? linkedRollNo,
    DateTime? lastUpdated,
  }) {
    return StockItem(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemType: itemType ?? this.itemType,
      quantity: quantity ?? this.quantity,
      linkedRollNo: linkedRollNo ?? this.linkedRollNo,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itemId': itemId,
      'itemName': itemName,
      'itemType': itemType,
      'quantity': quantity,
      'linkedRollNo': linkedRollNo,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory StockItem.fromJson(Map<String, dynamic> json) {
    return StockItem(
      id: json['id'],
      itemId: json['itemId'],
      itemName: json['itemName'],
      itemType: json['itemType'],
      quantity: json['quantity'],
      linkedRollNo: json['linkedRollNo'],
      lastUpdated: DateTime.parse(json['lastUpdated']),
    );
  }
}

class StockRepository {
  static final StockRepository _instance = StockRepository._internal();
  factory StockRepository() => _instance;
  StockRepository._internal();

  final List<StockItem> _stockItems = [
    StockItem(
      id: '1',
      itemId: 'RK001',
      itemName: 'Navy Blue Fabric',
      itemType: 'fabric',
      quantity: 15,
      linkedRollNo: 'RK001',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    StockItem(
      id: '2',
      itemId: 'RK002',
      itemName: 'Forest Green Fabric',
      itemType: 'fabric',
      quantity: 8,
      linkedRollNo: 'RK002',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    StockItem(
      id: '3',
      itemId: 'RK003',
      itemName: 'Crimson Red Fabric',
      itemType: 'fabric',
      quantity: 12,
      linkedRollNo: 'RK003',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    StockItem(
      id: '4',
      itemId: 'RK004',
      itemName: 'Golden Yellow Fabric',
      itemType: 'fabric',
      quantity: 6,
      linkedRollNo: 'RK004',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    StockItem(
      id: '5',
      itemId: 'RK005',
      itemName: 'Charcoal Grey Fabric',
      itemType: 'fabric',
      quantity: 20,
      linkedRollNo: 'RK005',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    StockItem(
      id: '6',
      itemId: 'GM001',
      itemName: 'Classic Cotton Shirt',
      itemType: 'garment',
      quantity: 45,
      linkedRollNo: 'RK001',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    StockItem(
      id: '7',
      itemId: 'GM002',
      itemName: 'Premium Denim Jeans',
      itemType: 'garment',
      quantity: 30,
      linkedRollNo: 'RK002',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    StockItem(
      id: '8',
      itemId: 'GM003',
      itemName: 'Silk Evening Dress',
      itemType: 'garment',
      quantity: 18,
      linkedRollNo: 'RK003',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    StockItem(
      id: '9',
      itemId: 'GM004',
      itemName: 'Wool Winter Coat',
      itemType: 'garment',
      quantity: 12,
      linkedRollNo: 'RK004',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    StockItem(
      id: '10',
      itemId: 'GM005',
      itemName: 'Casual T-Shirt',
      itemType: 'garment',
      quantity: 85,
      linkedRollNo: 'RK005',
      lastUpdated: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  List<StockItem> getAllStockItems() => List.from(_stockItems);

  StockItem? getStockItemById(String id) {
    try {
      return _stockItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  StockItem? getStockItemByItemId(String itemId) {
    try {
      return _stockItems.firstWhere((item) => item.itemId == itemId);
    } catch (e) {
      return null;
    }
  }

  List<StockItem> getStockItemsByType(String itemType) {
    return _stockItems.where((item) => item.itemType == itemType).toList();
  }

  List<StockItem> getStockItemsByRollNo(String rollNo) {
    return _stockItems.where((item) => item.linkedRollNo == rollNo).toList();
  }

  List<StockItem> getLowStockItems(int threshold) {
    return _stockItems.where((item) => item.quantity <= threshold).toList();
  }

  Future<void> updateStockQuantity(String itemId, int newQuantity) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _stockItems.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      final item = _stockItems[index];
      _stockItems[index] = item.copyWith(
        quantity: newQuantity,
        lastUpdated: DateTime.now(),
      );
    }
  }

  Future<void> addStock(String itemId, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _stockItems.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      final item = _stockItems[index];
      _stockItems[index] = item.copyWith(
        quantity: item.quantity + quantity,
        lastUpdated: DateTime.now(),
      );
    }
  }

  Future<void> removeStock(String itemId, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _stockItems.indexWhere((item) => item.itemId == itemId);
    if (index != -1) {
      final item = _stockItems[index];
      final newQuantity = (item.quantity - quantity).clamp(0, item.quantity);
      _stockItems[index] = item.copyWith(
        quantity: newQuantity,
        lastUpdated: DateTime.now(),
      );
    }
  }

  int getTotalStockItems() => _stockItems.length;
  
  int getTotalFabricStock() {
    return _stockItems
        .where((item) => item.itemType == 'fabric')
        .fold(0, (sum, item) => sum + item.quantity);
  }

  int getTotalGarmentStock() {
    return _stockItems
        .where((item) => item.itemType == 'garment')
        .fold(0, (sum, item) => sum + item.quantity);
  }

  Map<String, int> getStockByType() {
    final Map<String, int> distribution = {};
    for (final item in _stockItems) {
      distribution[item.itemType] = (distribution[item.itemType] ?? 0) + item.quantity;
    }
    return distribution;
  }

  List<StockItem> getRecentlyUpdatedItems(int hours) {
    final cutoff = DateTime.now().subtract(Duration(hours: hours));
    return _stockItems.where((item) => item.lastUpdated.isAfter(cutoff)).toList();
  }
}
