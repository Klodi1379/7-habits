import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class ApiService {
  static const String _baseUrl = AppConstants.baseUrl;
  
  // Headers for requests
  static Map<String, String> get _baseHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get authenticated headers with JWT token
  static Future<Map<String, String>> get _authHeaders async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.accessTokenKey);
    
    final headers = Map<String, String>.from(_baseHeaders);
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  // Generic GET request
  static Future<http.Response> get(String endpoint, {bool requireAuth = true}) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = requireAuth ? await _authHeaders : _baseHeaders;
      
      AppHelpers.debugPrint('GET: $url');
      
      final response = await http.get(url, headers: headers);
      
      AppHelpers.debugPrint('GET Response: ${response.statusCode}');
      
      return response;
    } catch (e) {
      AppHelpers.debugPrint('GET Error: $e');
      rethrow;
    }
  }

  // Generic POST request
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = requireAuth ? await _authHeaders : _baseHeaders;
      
      AppHelpers.debugPrint('POST: $url');
      AppHelpers.debugPrint('POST Body: $body');
      
      final response = await http.post(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      
      AppHelpers.debugPrint('POST Response: ${response.statusCode}');
      
      return response;
    } catch (e) {
      AppHelpers.debugPrint('POST Error: $e');
      rethrow;
    }
  }

  // Generic PUT request
  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = requireAuth ? await _authHeaders : _baseHeaders;
      
      AppHelpers.debugPrint('PUT: $url');
      
      final response = await http.put(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      
      AppHelpers.debugPrint('PUT Response: ${response.statusCode}');
      
      return response;
    } catch (e) {
      AppHelpers.debugPrint('PUT Error: $e');
      rethrow;
    }
  }

  // Generic PATCH request
  static Future<http.Response> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = requireAuth ? await _authHeaders : _baseHeaders;
      
      AppHelpers.debugPrint('PATCH: $url');
      
      final response = await http.patch(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      
      AppHelpers.debugPrint('PATCH Response: ${response.statusCode}');
      
      return response;
    } catch (e) {
      AppHelpers.debugPrint('PATCH Error: $e');
      rethrow;
    }
  }

  // Generic DELETE request
  static Future<http.Response> delete(
    String endpoint, {
    bool requireAuth = true,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$endpoint');
      final headers = requireAuth ? await _authHeaders : _baseHeaders;
      
      AppHelpers.debugPrint('DELETE: $url');
      
      final response = await http.delete(url, headers: headers);
      
      AppHelpers.debugPrint('DELETE Response: ${response.statusCode}');
      
      return response;
    } catch (e) {
      AppHelpers.debugPrint('DELETE Error: $e');
      rethrow;
    }
  }

  // Handle API response and extract data
  static dynamic handleResponse(http.Response response) {
    AppHelpers.debugPrint('Response Body: ${response.body}');
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      return jsonDecode(response.body);
    } else {
      String errorMessage = 'Request failed';
      
      try {
        final errorData = jsonDecode(response.body);
        if (errorData is Map<String, dynamic>) {
          // Handle different error formats
          if (errorData.containsKey('detail')) {
            errorMessage = errorData['detail'];
          } else if (errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          } else if (errorData.containsKey('error')) {
            errorMessage = errorData['error'];
          } else {
            // Handle field-specific errors
            final errors = <String>[];
            errorData.forEach((key, value) {
              if (value is List) {
                errors.addAll(value.cast<String>());
              } else if (value is String) {
                errors.add(value);
              }
            });
            if (errors.isNotEmpty) {
              errorMessage = errors.join(', ');
            }
          }
        }
      } catch (e) {
        AppHelpers.debugPrint('Error parsing error response: $e');
      }
      
      throw ApiException(
        message: errorMessage,
        statusCode: response.statusCode,
      );
    }
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.accessTokenKey);
    return token != null;
  }

  // Store authentication tokens
  static Future<void> storeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.accessTokenKey, accessToken);
    await prefs.setString(AppConstants.refreshTokenKey, refreshToken);
  }

  // Get stored access token
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.accessTokenKey);
  }

  // Get stored refresh token
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.refreshTokenKey);
  }

  // Clear stored tokens (logout)
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.accessTokenKey);
    await prefs.remove(AppConstants.refreshTokenKey);
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.usernameKey);
  }

  // Refresh access token
  static Future<bool> refreshToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) {
        return false;
      }

      final response = await post(
        AppConstants.refreshEndpoint,
        body: {'refresh': refreshToken},
        requireAuth: false,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await storeTokens(
          accessToken: data['access'],
          refreshToken: data['refresh'] ?? refreshToken,
        );
        return true;
      }
      
      return false;
    } catch (e) {
      AppHelpers.debugPrint('Token refresh failed: $e');
      return false;
    }
  }
}

// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException({
    required this.message,
    required this.statusCode,
  });

  @override
  String toString() {
    return 'ApiException: $message (Status: $statusCode)';
  }
}

// Connection helper
class ConnectionHelper {
  static Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
