import 'package:flutter/material.dart';
import '../data/static_data.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    if (email.isNotEmpty && password.isNotEmpty) {
      if (email == 'demo@doitmyhack.com' && password == 'password123') {
        _currentUser = StaticData.currentUser;
        _isLoading = false;
        notifyListeners();
        return true;
      } else if (email.contains('@') && password.length >= 6) {
        _currentUser = StaticData.currentUser.copyWith(email: email);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    }

    _errorMessage = 'Invalid email or password';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    if (name.isNotEmpty && email.contains('@') && password.length >= 6) {
      _currentUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _errorMessage = 'Please fill all fields correctly';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> updateProfile(User updatedUser) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _currentUser = updatedUser;
    StaticData.currentUser = updatedUser;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    if (currentPassword == 'password123' && newPassword.length >= 6) {
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _errorMessage = 'Current password is incorrect';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}