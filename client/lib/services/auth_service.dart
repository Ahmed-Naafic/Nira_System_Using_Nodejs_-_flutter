import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';

  // Login
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
  ) async {
    try {
      final url = ApiConfig.getUrl(ApiConfig.login);
      print('🔐 Attempting login to: $url');
      print('👤 Username: $username');

      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Connection timeout - Server did not respond');
            },
          );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      // Try to parse JSON
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        // If not 200 and not JSON, return status error
        if (response.statusCode != 200) {
          return {
            'success': false,
            'message':
                'Server error (${response.statusCode}): ${response.body}',
          };
        }
        return {
          'success': false,
          'message': 'Invalid server response: ${response.body}',
        };
      }

      // Check HTTP status code (handling non-200 but valid JSON responses)
      if (response.statusCode == 401) {
        return {
          'success': false,
          'message':
              data['message'] ??
              'Incorrect username or password. Please make sure.',
        };
      }

      if (response.statusCode != 200) {
        return {
          'success': false,
          'message': data['message'] ?? 'Server error (${response.statusCode})',
        };
      }

      if (data['success'] == true) {
        // Save tokens
        final prefs = await SharedPreferences.getInstance();
        if (data['data'] != null) {
          await prefs.setString(_tokenKey, data['data']['accessToken'] ?? '');
          await prefs.setString(
            _refreshTokenKey,
            data['data']['refreshToken'] ?? '',
          );

          // Save user data
          if (data['data']['user'] != null) {
            await prefs.setString(_userKey, jsonEncode(data['data']['user']));
          }

          return {
            'success': true,
            'user': User.fromJson(data['data']['user']),
            'permissions': data['data']['permissions'] ?? [],
            'menus': data['data']['menus'] ?? [],
          };
        } else {
          return {
            'success': false,
            'message': 'Invalid response format: missing data',
          };
        }
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } on http.ClientException catch (e) {
      print('❌ Network error: $e');
      return {
        'success': false,
        'message':
            'Cannot connect to server. Check your network connection and ensure the server is running at ${ApiConfig.baseUrl}',
      };
    } on FormatException catch (e) {
      print('❌ Format error: $e');
      return {
        'success': false,
        'message': 'Invalid server response format: ${e.message}',
      };
    } catch (e) {
      print('❌ Login error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // Get current user
  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http
          .get(
            Uri.parse(ApiConfig.getUrl(ApiConfig.me)),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Connection timeout');
            },
          );

      if (response.statusCode != 200) {
        return {
          'success': false,
          'message': 'Server error (${response.statusCode})',
        };
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'user': User.fromJson(data['user']),
          'permissions': data['permissions'] ?? [],
          'menus': data['menus'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get user',
        };
      }
    } on http.ClientException catch (e) {
      print('❌ Network error in getCurrentUser: $e');
      return {'success': false, 'message': 'Cannot connect to server'};
    } catch (e) {
      print('❌ Error in getCurrentUser: $e');
      return {'success': false, 'message': 'Connection error: ${e.toString()}'};
    }
  }

  // Logout
  static Future<bool> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await http.post(
          Uri.parse(ApiConfig.getUrl(ApiConfig.logout)),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (e) {
      // Continue with logout even if API call fails
    }

    // Clear local storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);

    return true;
  }

  // Get stored token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Get stored user
  static Future<User?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }
}
