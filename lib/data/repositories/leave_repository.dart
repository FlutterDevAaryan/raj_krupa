import 'package:raj_krupa/data/models/leave.dart';

class LeaveRepository {
  static final LeaveRepository _instance = LeaveRepository._internal();
  factory LeaveRepository() => _instance;
  LeaveRepository._internal();

  final List<Leave> _leaves = [
    Leave(
      id: '1',
      employeeId: 'EMP001',
      employeeName: 'John Doe',
      type: LeaveType.casual,
      startDate: DateTime.now().add(const Duration(days: 5)),
      endDate: DateTime.now().add(const Duration(days: 6)),
      numberOfDays: 2,
      reason: 'Personal work',
      status: LeaveStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Leave(
      id: '2',
      employeeId: 'EMP002',
      employeeName: 'Jane Smith',
      type: LeaveType.sick,
      startDate: DateTime.now().subtract(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 2)),
      numberOfDays: 3,
      reason: 'Not feeling well',
      status: LeaveStatus.approved,
      approvedBy: 'Admin',
      approvedDate: DateTime.now().subtract(const Duration(days: 2)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Leave(
      id: '3',
      employeeId: 'EMP003',
      employeeName: 'Mike Johnson',
      type: LeaveType.annual,
      startDate: DateTime.now().add(const Duration(days: 15)),
      endDate: DateTime.now().add(const Duration(days: 22)),
      numberOfDays: 7,
      reason: 'Family vacation',
      status: LeaveStatus.approved,
      approvedBy: 'Admin',
      approvedDate: DateTime.now().subtract(const Duration(days: 5)),
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    Leave(
      id: '4',
      employeeId: 'EMP004',
      employeeName: 'Sarah Wilson',
      type: LeaveType.maternity,
      startDate: DateTime.now().add(const Duration(days: 30)),
      endDate: DateTime.now().add(const Duration(days: 120)),
      numberOfDays: 90,
      reason: 'Maternity leave',
      status: LeaveStatus.approved,
      approvedBy: 'Admin',
      approvedDate: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Leave(
      id: '5',
      employeeId: 'EMP005',
      employeeName: 'David Brown',
      type: LeaveType.casual,
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      endDate: DateTime.now().subtract(const Duration(days: 9)),
      numberOfDays: 2,
      reason: 'Wedding function',
      status: LeaveStatus.rejected,
      approvedBy: 'Admin',
      approvedDate: DateTime.now().subtract(const Duration(days: 12)),
      rejectionReason: 'Insufficient notice period',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  List<Leave> getAllLeaves() {
    return List.from(_leaves);
  }

  Leave? getLeaveById(String id) {
    try {
      return _leaves.firstWhere((leave) => leave.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Leave> getLeavesByEmployeeId(String employeeId) {
    return _leaves.where((leave) => leave.employeeId == employeeId).toList();
  }

  List<Leave> getLeavesByStatus(LeaveStatus status) {
    return _leaves.where((leave) => leave.status == status).toList();
  }

  List<Leave> getLeavesByType(LeaveType type) {
    return _leaves.where((leave) => leave.type == type).toList();
  }

  Leave createLeave(Leave leave) {
    final newLeave = leave.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
    );
    _leaves.add(newLeave);
    return newLeave;
  }

  Leave updateLeave(Leave leave) {
    final index = _leaves.indexWhere((l) => l.id == leave.id);
    if (index != -1) {
      _leaves[index] = leave;
      return leave;
    }
    throw Exception('Leave not found');
  }

  void deleteLeave(String id) {
    _leaves.removeWhere((leave) => leave.id == id);
  }

  List<Leave> searchLeaves(String query) {
    return _leaves.where((leave) {
      return leave.employeeName.toLowerCase().contains(query.toLowerCase()) ||
             leave.reason.toLowerCase().contains(query.toLowerCase()) ||
             leave.employeeId.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  List<Leave> getLeavesByDateRange(DateTime startDate, DateTime endDate) {
    return _leaves.where((leave) {
      return (leave.startDate.isAfter(startDate) || leave.startDate.isAtSameMomentAs(startDate)) &&
             (leave.endDate.isBefore(endDate) || leave.endDate.isAtSameMomentAs(endDate));
    }).toList();
  }

  List<Leave> getPendingLeaves() {
    return _leaves.where((leave) => leave.status == LeaveStatus.pending).toList();
  }

  List<Leave> getApprovedLeaves() {
    return _leaves.where((leave) => leave.status == LeaveStatus.approved).toList();
  }

  List<Leave> getRejectedLeaves() {
    return _leaves.where((leave) => leave.status == LeaveStatus.rejected).toList();
  }
}
