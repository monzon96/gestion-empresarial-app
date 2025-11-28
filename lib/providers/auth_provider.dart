import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _username;
  String? _email;
  String? _rol;
  String? _rolDisplay;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get username => _username;
  String? get email => _email;
  String? get rol => _rol;
  String? get rolDisplay => _rolDisplay;
  String? get errorMessage => _errorMessage;

  // Verificar si el usuario ya está autenticado
  Future<void> checkAuthStatus() async {
    final token = await ApiService.getToken();
    _isAuthenticated = token != null;
    notifyListeners();
  }

  // Login
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userData = await ApiService.login(username, password);
      _isAuthenticated = true;
      _username = userData['username'];
      _email = userData['email'];
      _rol = userData['rol'];
      _rolDisplay = userData['rol_display'];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await ApiService.logout();
    _isAuthenticated = false;
    _username = null;
    _email = null;
    _rol = null;
    _rolDisplay = null;
    notifyListeners();
  }
}