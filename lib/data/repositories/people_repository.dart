import '../models/user.dart';

class AttendanceRecord {
  final String id;
  final String userId;
  final DateTime date;
  final DateTime checkIn;
  final DateTime? checkOut;
  final String? notes;

  AttendanceRecord({
    required this.id,
    required this.userId,
    required this.date,
    required this.checkIn,
    this.checkOut,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),
      'checkIn': checkIn.toIso8601String(),
      'checkOut': checkOut?.toIso8601String(),
      'notes': notes,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'],
      userId: json['userId'],
      date: DateTime.parse(json['date']),
      checkIn: DateTime.parse(json['checkIn']),
      checkOut: json['checkOut'] != null ? DateTime.parse(json['checkOut']) : null,
      notes: json['notes'],
    );
  }
}

class PeopleRepository {
  static final PeopleRepository _instance = PeopleRepository._internal();
  factory PeopleRepository() => _instance;
  PeopleRepository._internal();

  final List<User> _users = [
    User(
      id: '1',
      name: 'Raj Kumar',
      email: 'owner@rk.com',
      phone: '+91 9876543210',
      role: UserRole.owner,
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
    ),
    User(
      id: '2',
      name: 'Priya Sharma',
      email: 'admin@rk.com',
      phone: '+91 9876543211',
      role: UserRole.admin,
      createdAt: DateTime.now().subtract(const Duration(days: 300)),
    ),
    User(
      id: '3',
      name: 'Amit Patel',
      email: 'staff@rk.com',
      phone: '+91 9876543212',
      role: UserRole.staff,
      createdAt: DateTime.now().subtract(const Duration(days: 200)),
    ),
    User(
      id: '4',
      name: 'Sita Devi',
      email: 'emp@rk.com',
      phone: '+91 9876543213',
      role: UserRole.employee,
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
    ),
    User(
      id: '5',
      name: 'Rahul Singh',
      email: 'rahul@rk.com',
      phone: '+91 9876543214',
      role: UserRole.staff,
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    User(
      id: '6',
      name: 'Meera Patel',
      email: 'meera@rk.com',
      phone: '+91 9876543215',
      role: UserRole.employee,
      createdAt: DateTime.now().subtract(const Duration(days: 80)),
    ),
  ];

  final List<AttendanceRecord> _attendanceRecords = [
    AttendanceRecord(
      id: '1',
      userId: '4',
      date: DateTime.now(),
      checkIn: DateTime.now().subtract(const Duration(hours: 8)),
      checkOut: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AttendanceRecord(
      id: '2',
      userId: '3',
      date: DateTime.now(),
      checkIn: DateTime.now().subtract(const Duration(hours: 9)),
      checkOut: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AttendanceRecord(
      id: '3',
      userId: '6',
      date: DateTime.now(),
      checkIn: DateTime.now().subtract(const Duration(hours: 7)),
      checkOut: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  List<User> getAllUsers() => List.from(_users);

  User? getUserById(String id) {
    try {
      return _users.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  List<User> getUsersByRole(UserRole role) {
    return _users.where((user) => user.role == role).toList();
  }

  List<User> getUsersByStatus(UserStatus status) {
    return _users.where((user) => user.status == status).toList();
  }

  Future<void> addUser(User user) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _users.add(user);
  }

  Future<void> updateUser(User user) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
    }
  }

  Future<void> deleteUser(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _users.removeWhere((user) => user.id == id);
  }

  // Attendance methods
  List<AttendanceRecord> getAttendanceByUser(String userId) {
    return _attendanceRecords.where((record) => record.userId == userId).toList();
  }

  List<AttendanceRecord> getAttendanceByDate(DateTime date) {
    return _attendanceRecords.where((record) => 
      record.date.year == date.year &&
      record.date.month == date.month &&
      record.date.day == date.day
    ).toList();
  }

  Future<void> markAttendance(String userId, DateTime checkIn) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final record = AttendanceRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      date: DateTime.now(),
      checkIn: checkIn,
    );
    _attendanceRecords.add(record);
  }

  Future<void> markCheckOut(String userId, DateTime checkOut) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final today = DateTime.now();
    final record = _attendanceRecords.where((r) => 
      r.userId == userId &&
      r.date.year == today.year &&
      r.date.month == today.month &&
      r.date.day == today.day
    ).firstOrNull;
    
    if (record != null) {
      final index = _attendanceRecords.indexOf(record);
      _attendanceRecords[index] = AttendanceRecord(
        id: record.id,
        userId: record.userId,
        date: record.date,
        checkIn: record.checkIn,
        checkOut: checkOut,
        notes: record.notes,
      );
    }
  }

  int getTotalUsers() => _users.length;
  
  int getUsersByRoleCount(UserRole role) {
    return _users.where((user) => user.role == role).length;
  }

  Map<UserRole, int> getRoleDistribution() {
    final Map<UserRole, int> distribution = {};
    for (final role in UserRole.values) {
      distribution[role] = _users.where((user) => user.role == role).length;
    }
    return distribution;
  }
}
