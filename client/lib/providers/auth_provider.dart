import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  List<String> _permissions = [];
  List<dynamic> _menus = [];
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  User? get user => _user;
  List<String> get permissions => _permissions;
  List<dynamic> get menus => _menus;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Check if user has permission
  bool hasPermission(String permission) {
    return _permissions.contains(permission);
  }

  // Initialize auth state
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Quick check - if no token, skip API call
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      if (token == null || token.isEmpty) {
        print('ℹ️ No token found - skipping auth check');
        _isAuthenticated = false;
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Only check with server if token exists - with strict timeout
      print('🔍 Token found, checking with server...');
      final result = await AuthService.getCurrentUser().timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          print('⚠️ Get current user timeout - clearing token');
          return {'success': false, 'message': 'Connection timeout'};
        },
      );

      if (result['success'] == true) {
        _user = result['user'];
        _permissions = List<String>.from(result['permissions'] ?? []);
        _menus = result['menus'] ?? [];
        _isAuthenticated = true;
        print('✅ User authenticated: ${_user?.username}');
      } else {
        // Token might be invalid, clear auth quickly
        print('❌ Auth check failed: ${result['message']}');
        _isAuthenticated = false;
        // Clear token without waiting for server
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('access_token');
          await prefs.remove('refresh_token');
          await prefs.remove('user_data');
        } catch (_) {
          // Ignore errors
        }
      }
    } catch (e) {
      print('❌ Auth init error: $e');
      // On any error, assume not authenticated and clear tokens
      _isAuthenticated = false;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('access_token');
        await prefs.remove('refresh_token');
        await prefs.remove('user_data');
      } catch (_) {
        // Ignore errors
      }
    } finally {
      // Always set loading to false, even on errors
      _isLoading = false;
      notifyListeners();
      print(
        '✅ Auth init completed - isLoading: $_isLoading, isAuthenticated: $_isAuthenticated',
      );
    }
  }

  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await AuthService.login(username, password);

      if (result['success'] == true) {
        _user = result['user'];
        _permissions = List<String>.from(result['permissions'] ?? []);
        _menus = result['menus'] ?? [];
        _isAuthenticated = true;
        _errorMessage = null;
      } else {
        _isAuthenticated = false;
        _errorMessage = result['message'];
      }

      return result;
    } catch (e) {
      print('❌ Login error in provider: $e');
      _errorMessage = 'Login failed: ${e.toString()}';
      return {'success': false, 'message': _errorMessage};
    } finally {
      // Always set loading to false, even on errors
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await AuthService.logout();
    } catch (e) {
      print('❌ Logout error: $e');
      // Continue with logout even if API call fails
    } finally {
      _user = null;
      _permissions = [];
      _menus = [];
      _isAuthenticated = false;
      _isLoading = false;
      notifyListeners();
    }
  }
}
