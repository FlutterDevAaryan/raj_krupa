enum LeaveType { 
  casual, 
  sick, 
  annual, 
  maternity, 
  paternity, 
  unpaid, 
  other 
}

enum LeaveStatus { 
  pending, 
  approved, 
  rejected, 
  cancelled 
}

class Leave {
  final String id;
  final String employeeId;
  final String employeeName;
  final LeaveType type;
  final DateTime startDate;
  final DateTime endDate;
  final int numberOfDays;
  final String reason;
  final LeaveStatus status;
  final String? approvedBy;
  final DateTime? approvedDate;
  final String? rejectionReason;
  final DateTime createdAt;

  Leave({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.numberOfDays,
    required this.reason,
    required this.status,
    this.approvedBy,
    this.approvedDate,
    this.rejectionReason,
    required this.createdAt,
  });

  Leave copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    LeaveType? type,
    DateTime? startDate,
    DateTime? endDate,
    int? numberOfDays,
    String? reason,
    LeaveStatus? status,
    String? approvedBy,
    DateTime? approvedDate,
    String? rejectionReason,
    DateTime? createdAt,
  }) {
    return Leave(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      numberOfDays: numberOfDays ?? this.numberOfDays,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedDate: approvedDate ?? this.approvedDate,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'type': type.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'numberOfDays': numberOfDays,
      'reason': reason,
      'status': status.name,
      'approvedBy': approvedBy,
      'approvedDate': approvedDate?.toIso8601String(),
      'rejectionReason': rejectionReason,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Leave.fromJson(Map<String, dynamic> json) {
    return Leave(
      id: json['id'],
      employeeId: json['employeeId'],
      employeeName: json['employeeName'],
      type: LeaveType.values.firstWhere((e) => e.name == json['type']),
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      numberOfDays: json['numberOfDays'],
      reason: json['reason'],
      status: LeaveStatus.values.firstWhere((e) => e.name == json['status']),
      approvedBy: json['approvedBy'],
      approvedDate: json['approvedDate'] != null 
          ? DateTime.parse(json['approvedDate']) 
          : null,
      rejectionReason: json['rejectionReason'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
