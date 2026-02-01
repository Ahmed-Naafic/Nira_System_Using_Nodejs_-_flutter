import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/citizen_model.dart';
import 'auth_service.dart';

class CitizenService {
  // Get all citizens with pagination
  static Future<Map<String, dynamic>> getCitizens({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConfig.getUrl(ApiConfig.citizens)}?page=$page&limit=$limit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final citizens = (data['data'] as List)
            .map((json) => Citizen.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': citizens,
          'total': data['total'] ?? 0,
          'page': data['page'] ?? page,
          'limit': data['limit'] ?? limit,
          'totalPages': data['totalPages'] ?? 1,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch citizens',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Get citizen by National ID
  static Future<Map<String, dynamic>> getCitizenByNationalId(
      String nationalId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.getUrl(ApiConfig.citizens)}/$nationalId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'data': Citizen.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Citizen not found',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Search citizens
  static Future<Map<String, dynamic>> searchCitizens(String query) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConfig.getUrl(ApiConfig.citizenSearch)}?query=${Uri.encodeComponent(query)}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final citizens = (data['data'] as List)
            .map((json) => Citizen.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': citizens,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Search failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Create citizen with file uploads
  static Future<Map<String, dynamic>> createCitizen(
      Map<String, dynamic> citizenData,
      {String? imagePath, String? documentPath}) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.getUrl(ApiConfig.citizens)),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';

      // Add form fields
      citizenData.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          request.fields[key] = value.toString();
        }
      });

      // Add image file if provided
      if (imagePath != null && imagePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imagePath),
        );
      }

      // Add document file if provided
      if (documentPath != null && documentPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('document', documentPath),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'data': Citizen.fromJson(data['data']),
          'message': data['message'] ?? 'Citizen created successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create citizen',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Update citizen with file uploads
  static Future<Map<String, dynamic>> updateCitizen(
      String nationalId, Map<String, dynamic> citizenData,
      {String? imagePath, String? documentPath}) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('${ApiConfig.getUrl(ApiConfig.citizens)}/$nationalId'),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';

      // Add form fields
      citizenData.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          request.fields[key] = value.toString();
        }
      });

      // Add image file if provided
      if (imagePath != null && imagePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imagePath),
        );
      }

      // Add document file if provided
      if (documentPath != null && documentPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('document', documentPath),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'data': Citizen.fromJson(data['data']),
          'message': data['message'] ?? 'Citizen updated successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to update citizen',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Delete citizen (soft delete)
  static Future<Map<String, dynamic>> deleteCitizen(String nationalId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.getUrl(ApiConfig.citizens)}/$nationalId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'Citizen deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to delete citizen',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Get trash (deleted citizens)
  static Future<Map<String, dynamic>> getTrash({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConfig.getUrl(ApiConfig.citizenTrash)}?page=$page&limit=$limit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        final citizens = (data['data'] as List)
            .map((json) => Citizen.fromJson(json))
            .toList();

        return {
          'success': true,
          'data': citizens,
          'total': data['total'] ?? 0,
          'page': data['page'] ?? page,
          'limit': data['limit'] ?? limit,
          'totalPages': data['totalPages'] ?? 1,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to fetch trash',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Restore citizen
  static Future<Map<String, dynamic>> restoreCitizen(String nationalId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse(
            '${ApiConfig.getUrl(ApiConfig.citizenTrash)}/$nationalId/restore'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'Citizen restored successfully',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to restore citizen',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  // Permanently delete citizen
  static Future<Map<String, dynamic>> permanentlyDeleteCitizen(
      String nationalId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.getUrl(ApiConfig.citizenTrash)}/$nationalId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'Citizen permanently deleted',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to delete citizen',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }
}
