import '../models/fabric_roll.dart';

class FabricRepository {
  static final FabricRepository _instance = FabricRepository._internal();
  factory FabricRepository() => _instance;
  FabricRepository._internal();

  final List<FabricRoll> _fabricRolls = [
    FabricRoll(
      id: '1',
      rollNo: 'RK001',
      shade: 'Navy Blue',
      styleCode: 'ST001',
      width: 150.0,
      weightKg: 25.5,
      status: FabricStatus.available,
      processStage: FabricProcessStage.lab,
      purchaseDate: DateTime.now().subtract(const Duration(days: 30)),
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    FabricRoll(
      id: '2',
      rollNo: 'RK002',
      shade: 'Forest Green',
      styleCode: 'ST002',
      width: 160.0,
      weightKg: 28.0,
      status: FabricStatus.inProcess,
      processStage: FabricProcessStage.knitting,
      purchaseDate: DateTime.now().subtract(const Duration(days: 25)),
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    FabricRoll(
      id: '3',
      rollNo: 'RK003',
      shade: 'Crimson Red',
      styleCode: 'ST003',
      width: 145.0,
      weightKg: 22.8,
      status: FabricStatus.inProcess,
      processStage: FabricProcessStage.dyeing,
      purchaseDate: DateTime.now().subtract(const Duration(days: 20)),
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    FabricRoll(
      id: '4',
      rollNo: 'RK004',
      shade: 'Golden Yellow',
      styleCode: 'ST004',
      width: 155.0,
      weightKg: 30.2,
      status: FabricStatus.inProcess,
      processStage: FabricProcessStage.printing,
      purchaseDate: DateTime.now().subtract(const Duration(days: 15)),
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    FabricRoll(
      id: '5',
      rollNo: 'RK005',
      shade: 'Charcoal Grey',
      styleCode: 'ST005',
      width: 148.0,
      weightKg: 26.7,
      status: FabricStatus.completed,
      processStage: FabricProcessStage.quality,
      purchaseDate: DateTime.now().subtract(const Duration(days: 10)),
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    FabricRoll(
      id: '6',
      rollNo: 'RK006',
      shade: 'Royal Purple',
      styleCode: 'ST006',
      width: 152.0,
      weightKg: 24.9,
      status: FabricStatus.sold,
      processStage: FabricProcessStage.quality,
      purchaseDate: DateTime.now().subtract(const Duration(days: 5)),
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  List<FabricRoll> getAllFabricRolls() => List.from(_fabricRolls);

  FabricRoll? getFabricRollById(String id) {
    try {
      return _fabricRolls.firstWhere((roll) => roll.id == id);
    } catch (e) {
      return null;
    }
  }

  FabricRoll? getFabricRollByRollNo(String rollNo) {
    try {
      return _fabricRolls.firstWhere((roll) => roll.rollNo == rollNo);
    } catch (e) {
      return null;
    }
  }

  List<FabricRoll> getFabricRollsByStatus(FabricStatus status) {
    return _fabricRolls.where((roll) => roll.status == status).toList();
  }

  List<FabricRoll> getFabricRollsByProcessStage(FabricProcessStage stage) {
    return _fabricRolls.where((roll) => roll.processStage == stage).toList();
  }

  Future<void> addFabricRoll(FabricRoll fabricRoll) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _fabricRolls.add(fabricRoll);
  }

  Future<void> updateFabricRoll(FabricRoll fabricRoll) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _fabricRolls.indexWhere((roll) => roll.id == fabricRoll.id);
    if (index != -1) {
      _fabricRolls[index] = fabricRoll;
    }
  }

  Future<void> deleteFabricRoll(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _fabricRolls.removeWhere((roll) => roll.id == id);
  }

  int getTotalFabricRolls() => _fabricRolls.length;
  
  int getFabricRollsByStatusCount(FabricStatus status) {
    return _fabricRolls.where((roll) => roll.status == status).length;
  }

  Map<FabricProcessStage, int> getProcessStageDistribution() {
    final Map<FabricProcessStage, int> distribution = {};
    for (final stage in FabricProcessStage.values) {
      distribution[stage] = _fabricRolls.where((roll) => roll.processStage == stage).length;
    }
    return distribution;
  }
}
