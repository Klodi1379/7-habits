import '../models/models.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Register new user
  static Future<User> register(UserRegistration registration) async {
    final response = await ApiService.post(
      AppConstants.registerEndpoint,
      body: registration.toJson(),
      requireAuth: false,
    );

    final data = ApiService.handleResponse(response);
    
    // Store user info if registration includes user data
    if (data['user'] != null) {
      final user = User.fromJson(data['user']);
      await _storeUserInfo(user);
      return user;
    }
    
    throw ApiException(
      message: 'Registration successful but user data not returned',
      statusCode: response.statusCode,
    );
  }

  // Login user
  static Future<User> login(UserLogin loginData) async {
    final response = await ApiService.post(
      AppConstants.loginEndpoint,
      body: loginData.toJson(),
      requireAuth: false,
    );

    final data = ApiService.handleResponse(response);
    
    // Store tokens
    await ApiService.storeTokens(
      accessToken: data['access'],
      refreshToken: data['refresh'],
    );
    
    // Get user profile after login
    final user = await getCurrentUser();
    await _storeUserInfo(user);
    
    return user;
  }

  // Get current user profile
  static Future<User> getCurrentUser() async {
    final response = await ApiService.get(AppConstants.profileEndpoint);
    final data = ApiService.handleResponse(response);
    return User.fromJson(data);
  }

  // Update user profile
  static Future<User> updateProfile(Map<String, dynamic> updates) async {
    final response = await ApiService.patch(
      AppConstants.profileEndpoint,
      body: updates,
    );
    
    final data = ApiService.handleResponse(response);
    final user = User.fromJson(data);
    await _storeUserInfo(user);
    
    return user;
  }

  // Get user statistics
  static Future<UserStats> getUserStats() async {
    final response = await ApiService.get(AppConstants.userStatsEndpoint);
    final data = ApiService.handleResponse(response);
    return UserStats.fromJson(data);
  }

  // Logout user
  static Future<void> logout() async {
    await ApiService.clearTokens();
    await _clearUserInfo();
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    return await ApiService.isAuthenticated();
  }

  // Get stored user info
  static Future<User?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(AppConstants.userIdKey);
    final username = prefs.getString(AppConstants.usernameKey);
    
    if (userId != null && username != null) {
      try {
        // Try to get fresh user data
        return await getCurrentUser();
      } catch (e) {
        // If failed, return null (user needs to login again)
        return null;
      }
    }
    
    return null;
  }

  // Refresh authentication token
  static Future<bool> refreshAuthToken() async {
    return await ApiService.refreshToken();
  }

  // Store user info locally
  static Future<void> _storeUserInfo(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.userIdKey, user.id);
    await prefs.setString(AppConstants.usernameKey, user.username);
  }

  // Clear stored user info
  static Future<void> _clearUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.usernameKey);
  }

  // Check email availability (optional feature)
  static Future<bool> isEmailAvailable(String email) async {
    try {
      final response = await ApiService.post(
        '/api/auth/check-email/',
        body: {'email': email},
        requireAuth: false,
      );
      
      final data = ApiService.handleResponse(response);
      return data['available'] ?? false;
    } catch (e) {
      // If endpoint doesn't exist, assume email is available
      return true;
    }
  }

  // Check username availability (optional feature)
  static Future<bool> isUsernameAvailable(String username) async {
    try {
      final response = await ApiService.post(
        '/api/auth/check-username/',
        body: {'username': username},
        requireAuth: false,
      );
      
      final data = ApiService.handleResponse(response);
      return data['available'] ?? false;
    } catch (e) {
      // If endpoint doesn't exist, assume username is available
      return true;
    }
  }

  // Change password
  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await ApiService.post(
      '/api/auth/change-password/',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
    
    ApiService.handleResponse(response);
  }

  // Request password reset (if implemented on backend)
  static Future<void> requestPasswordReset(String email) async {
    final response = await ApiService.post(
      '/api/auth/password-reset/',
      body: {'email': email},
      requireAuth: false,
    );
    
    ApiService.handleResponse(response);
  }

  // Verify account (if email verification is implemented)
  static Future<void> verifyAccount(String token) async {
    final response = await ApiService.post(
      '/api/auth/verify/',
      body: {'token': token},
      requireAuth: false,
    );
    
    ApiService.handleResponse(response);
  }
}
