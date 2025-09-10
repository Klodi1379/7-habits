import 'package:get/get.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/helpers.dart';

class AuthController extends GetxController {
  // Observable state
  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final Rx<UserStats?> _userStats = Rx<UserStats?>(null);

  // Getters
  User? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  UserStats? get userStats => _userStats.value;

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  // Check if user is already authenticated
  Future<void> checkAuthStatus() async {
    try {
      _isLoading.value = true;
      
      final isAuthenticated = await AuthService.isLoggedIn();
      if (isAuthenticated) {
        final user = await AuthService.getStoredUser();
        if (user != null) {
          _currentUser.value = user;
          _isLoggedIn.value = true;
          // Load user stats
          await loadUserStats();
        } else {
          // Token exists but user data is invalid, logout
          await logout();
        }
      }
    } catch (e) {
      AppHelpers.debugPrint('Auth check failed: $e');
      await logout();
    } finally {
      _isLoading.value = false;
    }
  }

  // Register new user
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
    String? firstName,
    String? lastName,
  }) async {
    try {
      _isLoading.value = true;

      final registration = UserRegistration(
        username: username,
        email: email,
        password: password,
        passwordConfirm: passwordConfirm,
        firstName: firstName,
        lastName: lastName,
      );

      final user = await AuthService.register(registration);
      _currentUser.value = user;
      _isLoggedIn.value = true;
      
      AppHelpers.showSuccess('Registration successful! Welcome to 7Habits+');
      
      // Load user stats after registration
      await loadUserStats();
      
      return true;
    } catch (e) {
      AppHelpers.showError('Registration failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Login user
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    try {
      _isLoading.value = true;

      final loginData = UserLogin(
        username: username,
        password: password,
      );

      final user = await AuthService.login(loginData);
      _currentUser.value = user;
      _isLoggedIn.value = true;
      
      AppHelpers.showSuccess('Welcome back, ${user.fullName}!');
      
      // Load user stats after login
      await loadUserStats();
      
      return true;
    } catch (e) {
      AppHelpers.showError('Login failed: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      await AuthService.logout();
      _currentUser.value = null;
      _isLoggedIn.value = false;
      _userStats.value = null;
      
      AppHelpers.showSuccess('Logged out successfully');
    } catch (e) {
      AppHelpers.debugPrint('Logout error: $e');
    }
  }

  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    try {
      _isLoading.value = true;
      
      final updatedUser = await AuthService.updateProfile(updates);
      _currentUser.value = updatedUser;
      
      AppHelpers.showSuccess('Profile updated successfully');
      return true;
    } catch (e) {
      AppHelpers.showError('Failed to update profile: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Load user statistics
  Future<void> loadUserStats() async {
    try {
      final stats = await AuthService.getUserStats();
      _userStats.value = stats;
    } catch (e) {
      AppHelpers.debugPrint('Failed to load user stats: $e');
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    try {
      if (_isLoggedIn.value) {
        final user = await AuthService.getCurrentUser();
        _currentUser.value = user;
        await loadUserStats();
      }
    } catch (e) {
      AppHelpers.debugPrint('Failed to refresh user data: $e');
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _isLoading.value = true;
      
      await AuthService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      
      AppHelpers.showSuccess('Password changed successfully');
      return true;
    } catch (e) {
      AppHelpers.showError('Failed to change password: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Request password reset
  Future<bool> requestPasswordReset(String email) async {
    try {
      _isLoading.value = true;
      
      await AuthService.requestPasswordReset(email);
      AppHelpers.showSuccess('Password reset email sent');
      return true;
    } catch (e) {
      AppHelpers.showError('Failed to send reset email: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Check email availability
  Future<bool> isEmailAvailable(String email) async {
    try {
      return await AuthService.isEmailAvailable(email);
    } catch (e) {
      AppHelpers.debugPrint('Email availability check failed: $e');
      return true; // Assume available if check fails
    }
  }

  // Check username availability
  Future<bool> isUsernameAvailable(String username) async {
    try {
      return await AuthService.isUsernameAvailable(username);
    } catch (e) {
      AppHelpers.debugPrint('Username availability check failed: $e');
      return true; // Assume available if check fails
    }
  }

  // Update streak (called when user completes daily actions)
  void updateStreak(int newStreak) {
    if (_currentUser.value != null) {
      _currentUser.value = _currentUser.value!.copyWith(streakDays: newStreak);
    }
  }

  // Add points (called when user completes challenges)
  void addPoints(int points) {
    if (_currentUser.value != null) {
      final currentPoints = _currentUser.value!.points;
      _currentUser.value = _currentUser.value!.copyWith(points: currentPoints + points);
    }
  }

  // Add badge (called when user achieves milestones)
  void addBadge(String badge) {
    if (_currentUser.value != null) {
      final currentBadges = List<String>.from(_currentUser.value!.badges);
      if (!currentBadges.contains(badge)) {
        currentBadges.add(badge);
        _currentUser.value = _currentUser.value!.copyWith(badges: currentBadges);
        AppHelpers.showSuccess('New badge earned: $badge!');
      }
    }
  }

  // Get user initials for avatar
  String getUserInitials() {
    return _currentUser.value?.initials ?? 'U';
  }

  // Get user display name
  String getUserDisplayName() {
    return _currentUser.value?.fullName ?? 'User';
  }

  // Check if user has specific badge
  bool hasBadge(String badge) {
    return _currentUser.value?.badges.contains(badge) ?? false;
  }

  // Get user level based on total points
  int getUserLevel() {
    final points = _currentUser.value?.points ?? 0;
    if (points >= 10000) return 5; // Master
    if (points >= 5000) return 4;  // Advanced
    if (points >= 2000) return 3;  // Practicing
    if (points >= 500) return 2;   // Developing
    return 1; // Beginner
  }

  // Get points needed for next level
  int getPointsToNextLevel() {
    final points = _currentUser.value?.points ?? 0;
    if (points >= 10000) return 0; // Already at max level
    if (points >= 5000) return 10000 - points;
    if (points >= 2000) return 5000 - points;
    if (points >= 500) return 2000 - points;
    return 500 - points;
  }
}
