enum FabricProcessStage { lab, knitting, dyeing, printing, quality }
enum FabricStatus { available, inProcess, completed, sold }

class FabricRoll {
  final String id;
  final String rollNo;
  final String shade;
  final String styleCode;
  final double width;
  final double weightKg;
  final FabricStatus status;
  final FabricProcessStage processStage;
  final DateTime purchaseDate;
  final DateTime createdAt;

  FabricRoll({
    required this.id,
    required this.rollNo,
    required this.shade,
    required this.styleCode,
    required this.width,
    required this.weightKg,
    this.status = FabricStatus.available,
    this.processStage = FabricProcessStage.lab,
    required this.purchaseDate,
    required this.createdAt,
  });

  FabricRoll copyWith({
    String? id,
    String? rollNo,
    String? shade,
    String? styleCode,
    double? width,
    double? weightKg,
    FabricStatus? status,
    FabricProcessStage? processStage,
    DateTime? purchaseDate,
    DateTime? createdAt,
  }) {
    return FabricRoll(
      id: id ?? this.id,
      rollNo: rollNo ?? this.rollNo,
      shade: shade ?? this.shade,
      styleCode: styleCode ?? this.styleCode,
      width: width ?? this.width,
      weightKg: weightKg ?? this.weightKg,
      status: status ?? this.status,
      processStage: processStage ?? this.processStage,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rollNo': rollNo,
      'shade': shade,
      'styleCode': styleCode,
      'width': width,
      'weightKg': weightKg,
      'status': status.name,
      'processStage': processStage.name,
      'purchaseDate': purchaseDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FabricRoll.fromJson(Map<String, dynamic> json) {
    return FabricRoll(
      id: json['id'],
      rollNo: json['rollNo'],
      shade: json['shade'],
      styleCode: json['styleCode'],
      width: json['width'].toDouble(),
      weightKg: json['weightKg'].toDouble(),
      status: FabricStatus.values.firstWhere((e) => e.name == json['status']),
      processStage: FabricProcessStage.values.firstWhere((e) => e.name == json['processStage']),
      purchaseDate: DateTime.parse(json['purchaseDate']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
