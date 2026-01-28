import 'package:flutter/material.dart';
import '../data/models/user.dart';
import '../data/repositories/auth_repository.dart';

class AppProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AppProvider() {
    _authRepository.userStream.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  Future<User?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authRepository.login(email, password);
      _isLoading = false;
      notifyListeners();
      return user;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authRepository.logout();
    
    // Ensure user state is cleared
    _currentUser = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> switchRole(UserRole role) async {
    await _authRepository.switchRole(role);
  }

  List<User> getDemoUsers() => _authRepository.getDemoUsers();

  bool hasPermission(UserRole requiredRole) {
    if (_currentUser == null) return false;
    
    switch (requiredRole) {
      case UserRole.owner:
        return _currentUser!.role == UserRole.owner;
      case UserRole.admin:
        return _currentUser!.role == UserRole.owner || _currentUser!.role == UserRole.admin;
      case UserRole.staff:
        return _currentUser!.role == UserRole.owner || 
               _currentUser!.role == UserRole.admin || 
               _currentUser!.role == UserRole.staff;
      case UserRole.employee:
        return true; // Everyone has employee-level access
      default:
        return true; // Default to allowing access for new roles
    }
  }

  bool canManageUsers() {
    return hasPermission(UserRole.admin);
  }

  bool canDeleteItems() {
    return hasPermission(UserRole.staff);
  }

  bool canViewAnalytics() {
    return hasPermission(UserRole.owner);
  }

  @override
  void dispose() {
    _authRepository.dispose();
    super.dispose();
  }
}
