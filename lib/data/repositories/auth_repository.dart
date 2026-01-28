import 'dart:async';
import '../models/user.dart';

class AuthRepository {
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  User? _currentUser;
  final StreamController<User?> _userController = StreamController<User?>.broadcast();

  // Demo users
  final List<User> _demoUsers = [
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
    // Production Management Users
    User(
      id: '5',
      name: 'Ramesh Kumar',
      email: 'fabric@rk.com',
      phone: '+91 9876543214',
      role: UserRole.fabricManager,
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    User(
      id: '6',
      name: 'Lakshmi Devi',
      email: 'garment@rk.com',
      phone: '+91 9876543215',
      role: UserRole.garmentManager,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    User(
      id: '7',
      name: 'Krishna Rao',
      email: 'lab@rk.com',
      phone: '+91 9876543216',
      role: UserRole.labTechnician,
      createdAt: DateTime.now().subtract(const Duration(days: 80)),
    ),
    User(
      id: '8',
      name: 'Venkatesh',
      email: 'knitting@rk.com',
      phone: '+91 9876543217',
      role: UserRole.knittingOperator,
      createdAt: DateTime.now().subtract(const Duration(days: 70)),
    ),
    User(
      id: '9',
      name: 'Ganesh',
      email: 'dyeing@rk.com',
      phone: '+91 9876543218',
      role: UserRole.dyeingOperator,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    User(
      id: '10',
      name: 'Murugan',
      email: 'printing@rk.com',
      phone: '+91 9876543219',
      role: UserRole.printingOperator,
      createdAt: DateTime.now().subtract(const Duration(days: 50)),
    ),
    User(
      id: '11',
      name: 'Arun Kumar',
      email: 'quality@rk.com',
      phone: '+91 9876543220',
      role: UserRole.qualityInspector,
      createdAt: DateTime.now().subtract(const Duration(days: 40)),
    ),
    User(
      id: '12',
      name: 'Meera',
      email: 'design@rk.com',
      phone: '+91 9876543221',
      role: UserRole.designStudio,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    User(
      id: '13',
      name: 'Balaji',
      email: 'cutting@rk.com',
      phone: '+91 9876543222',
      role: UserRole.cuttingOperator,
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    User(
      id: '14',
      name: 'Sundar',
      email: 'sewing@rk.com',
      phone: '+91 9876543223',
      role: UserRole.sewingOperator,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    User(
      id: '15',
      name: 'Karthik',
      email: 'embroidery@rk.com',
      phone: '+91 9876543224',
      role: UserRole.embroideryOperator,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
  ];

  Stream<User?> get userStream => _userController.stream;
  User? get currentUser => _currentUser;

  Future<User?> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    // Demo login - password is always 123456
    if (password != '123456') {
      return null;
    }

    final user = _demoUsers.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('User not found'),
    );

    _currentUser = user;
    _userController.add(user);
    return user;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    _userController.add(null);
  }

  Future<void> switchRole(UserRole role) async {
    if (_currentUser == null) return;
    
    final newUser = _currentUser!.copyWith(role: role);
    _currentUser = newUser;
    _userController.add(newUser);
  }

  List<User> getDemoUsers() => List.from(_demoUsers);

  void dispose() {
    _userController.close();
  }
}
