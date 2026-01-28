import '../models/garment.dart';

class GarmentRepository {
  static final GarmentRepository _instance = GarmentRepository._internal();
  factory GarmentRepository() => _instance;
  GarmentRepository._internal();

  final List<Garment> _garments = [
    Garment(
      id: '1',
      garmentId: 'GM001',
      name: 'Classic Cotton Shirt',
      category: 'Shirts',
      sizeRange: 'S-XXL',
      sourceRollNo: 'RK001',
      processStage: GarmentProcessStage.design,
      qty: 50,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    Garment(
      id: '2',
      garmentId: 'GM002',
      name: 'Premium Denim Jeans',
      category: 'Jeans',
      sizeRange: '28-36',
      sourceRollNo: 'RK002',
      processStage: GarmentProcessStage.cutting,
      qty: 75,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    Garment(
      id: '3',
      garmentId: 'GM003',
      name: 'Silk Evening Dress',
      category: 'Dresses',
      sizeRange: 'XS-L',
      sourceRollNo: 'RK003',
      processStage: GarmentProcessStage.sewing,
      qty: 30,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Garment(
      id: '4',
      garmentId: 'GM004',
      name: 'Wool Winter Coat',
      category: 'Outerwear',
      sizeRange: 'M-XXL',
      sourceRollNo: 'RK004',
      processStage: GarmentProcessStage.embroidery,
      qty: 25,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
    ),
    Garment(
      id: '5',
      garmentId: 'GM005',
      name: 'Casual T-Shirt',
      category: 'T-Shirts',
      sizeRange: 'S-XXL',
      sourceRollNo: 'RK005',
      processStage: GarmentProcessStage.printing,
      qty: 100,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
    Garment(
      id: '6',
      garmentId: 'GM006',
      name: 'Formal Business Suit',
      category: 'Suits',
      sizeRange: 'S-XXL',
      sourceRollNo: 'RK006',
      processStage: GarmentProcessStage.laboratory,
      qty: 20,
      status: GarmentStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Garment(
      id: '7',
      garmentId: 'GM007',
      name: 'Summer Linen Pants',
      category: 'Pants',
      sizeRange: '28-40',
      sourceRollNo: 'RK001',
      processStage: GarmentProcessStage.design,
      qty: 60,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Garment(
      id: '8',
      garmentId: 'GM008',
      name: 'Knit Sweater',
      category: 'Sweaters',
      sizeRange: 'S-XXL',
      sourceRollNo: 'RK002',
      processStage: GarmentProcessStage.cutting,
      qty: 40,
      status: GarmentStatus.inProduction,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<Garment> getAllGarments() => List.from(_garments);

  Garment? getGarmentById(String id) {
    try {
      return _garments.firstWhere((garment) => garment.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Garment> getGarmentsBySourceRoll(String rollNo) {
    return _garments.where((garment) => garment.sourceRollNo == rollNo).toList();
  }

  List<Garment> getGarmentsByStatus(GarmentStatus status) {
    return _garments.where((garment) => garment.status == status).toList();
  }

  List<Garment> getGarmentsByProcessStage(GarmentProcessStage stage) {
    return _garments.where((garment) => garment.processStage == stage).toList();
  }

  List<Garment> getGarmentsByCategory(String category) {
    return _garments.where((garment) => garment.category == category).toList();
  }

  Future<void> addGarment(Garment garment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _garments.add(garment);
  }

  Future<void> updateGarment(Garment garment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _garments.indexWhere((g) => g.id == garment.id);
    if (index != -1) {
      _garments[index] = garment;
    }
  }

  Future<void> deleteGarment(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _garments.removeWhere((garment) => garment.id == id);
  }

  int getTotalGarments() => _garments.length;
  
  int getGarmentsByStatusCount(GarmentStatus status) {
    return _garments.where((garment) => garment.status == status).length;
  }

  Map<GarmentProcessStage, int> getProcessStageDistribution() {
    final Map<GarmentProcessStage, int> distribution = {};
    for (final stage in GarmentProcessStage.values) {
      distribution[stage] = _garments.where((garment) => garment.processStage == stage).length;
    }
    return distribution;
  }

  Map<String, int> getCategoryDistribution() {
    final Map<String, int> distribution = {};
    for (final garment in _garments) {
      distribution[garment.category] = (distribution[garment.category] ?? 0) + 1;
    }
    return distribution;
  }
}
