import '../models/wastage.dart';

class WastageRepository {
  static final WastageRepository _instance = WastageRepository._internal();
  factory WastageRepository() => _instance;
  WastageRepository._internal();

  final List<Wastage> _wastageRecords = [
    Wastage(
      id: '1',
      date: DateTime.now().subtract(const Duration(days: 10)),
      module: WastageModule.fabric,
      reason: 'Dyeing process error',
      approxKg: 2.5,
      units: 0,
      notes: 'Color mismatch in batch RK003',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Wastage(
      id: '2',
      date: DateTime.now().subtract(const Duration(days: 8)),
      module: WastageModule.garment,
      reason: 'Cutting error',
      approxKg: 0,
      units: 5,
      notes: 'Pattern cutting mistake in GM002',
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
    Wastage(
      id: '3',
      date: DateTime.now().subtract(const Duration(days: 6)),
      module: WastageModule.fabric,
      reason: 'Printing defect',
      approxKg: 1.8,
      units: 0,
      notes: 'Print alignment issue in RK004',
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    Wastage(
      id: '4',
      date: DateTime.now().subtract(const Duration(days: 4)),
      module: WastageModule.garment,
      reason: 'Sewing defect',
      approxKg: 0,
      units: 3,
      notes: 'Stitching error in GM003 batch',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    Wastage(
      id: '5',
      date: DateTime.now().subtract(const Duration(days: 2)),
      module: WastageModule.fabric,
      reason: 'Quality rejection',
      approxKg: 3.2,
      units: 0,
      notes: 'Fabric quality below standard RK005',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Wastage(
      id: '6',
      date: DateTime.now().subtract(const Duration(days: 1)),
      module: WastageModule.garment,
      reason: 'Embroidery error',
      approxKg: 0,
      units: 2,
      notes: 'Design embroidery mistake in GM004',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  List<Wastage> getAllWastageRecords() => List.from(_wastageRecords);

  Wastage? getWastageById(String id) {
    try {
      return _wastageRecords.firstWhere((wastage) => wastage.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Wastage> getWastageByModule(WastageModule module) {
    return _wastageRecords.where((wastage) => wastage.module == module).toList();
  }

  List<Wastage> getWastageByDateRange(DateTime start, DateTime end) {
    return _wastageRecords.where((wastage) => 
      wastage.date.isAfter(start.subtract(const Duration(days: 1))) &&
      wastage.date.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  List<Wastage> getWastageByReason(String reason) {
    return _wastageRecords.where((wastage) => 
      wastage.reason.toLowerCase().contains(reason.toLowerCase())
    ).toList();
  }

  Future<void> addWastage(Wastage wastage) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _wastageRecords.add(wastage);
  }

  Future<void> updateWastage(Wastage wastage) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _wastageRecords.indexWhere((w) => w.id == wastage.id);
    if (index != -1) {
      _wastageRecords[index] = wastage;
    }
  }

  Future<void> deleteWastage(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _wastageRecords.removeWhere((wastage) => wastage.id == id);
  }

  int getTotalWastageRecords() => _wastageRecords.length;
  
  double getTotalWastageKg() {
    return _wastageRecords.fold(0, (sum, wastage) => sum + wastage.approxKg);
  }

  int getTotalWastageUnits() {
    return _wastageRecords.fold(0, (sum, wastage) => sum + wastage.units);
  }

  Map<WastageModule, double> getWastageKgByModule() {
    final Map<WastageModule, double> distribution = {};
    for (final module in WastageModule.values) {
      distribution[module] = _wastageRecords
          .where((wastage) => wastage.module == module)
          .fold(0, (sum, wastage) => sum + wastage.approxKg);
    }
    return distribution;
  }

  Map<WastageModule, int> getWastageUnitsByModule() {
    final Map<WastageModule, int> distribution = {};
    for (final module in WastageModule.values) {
      distribution[module] = _wastageRecords
          .where((wastage) => wastage.module == module)
          .fold(0, (sum, wastage) => sum + wastage.units);
    }
    return distribution;
  }

  Map<String, int> getReasonDistribution() {
    final Map<String, int> distribution = {};
    for (final wastage in _wastageRecords) {
      distribution[wastage.reason] = (distribution[wastage.reason] ?? 0) + 1;
    }
    return distribution;
  }
}
