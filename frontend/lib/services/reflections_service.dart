import '../models/models.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import 'api_service.dart';

class ReflectionsService {
  // Create a new daily reflection
  static Future<DailyReflection> createReflection(CreateReflectionRequest request) async {
    final response = await ApiService.post(
      AppConstants.reflectionsEndpoint,
      body: request.toJson(),
    );
    
    final data = ApiService.handleResponse(response);
    
    // The backend returns the created reflection data
    // We need to fetch the full reflection with habit details
    if (data['id'] != null) {
      return getReflectionById(data['id']);
    }
    
    throw ApiException(
      message: 'Reflection created but ID not returned',
      statusCode: response.statusCode,
    );
  }

  // Get all reflections for current user
  static Future<List<DailyReflection>> getAllReflections({
    int? habitId,
    DateTime? date,
  }) async {
    String endpoint = AppConstants.reflectionsEndpoint;
    
    // Add query parameters
    final queryParams = <String>[];
    if (habitId != null) {
      queryParams.add('habit_id=$habitId');
    }
    if (date != null) {
      queryParams.add('date=${AppHelpers.formatDate(date)}');
    }
    
    if (queryParams.isNotEmpty) {
      endpoint += '?${queryParams.join('&')}';
    }
    
    final response = await ApiService.get(endpoint);
    final data = ApiService.handleResponse(response);
    
    if (data is List) {
      return data.map((reflectionJson) => DailyReflection.fromJson(reflectionJson as Map<String, dynamic>)).toList();
    }
    
    throw ApiException(
      message: 'Invalid response format for reflections',
      statusCode: response.statusCode,
    );
  }

  // Get specific reflection by ID
  static Future<DailyReflection> getReflectionById(int reflectionId) async {
    final response = await ApiService.get('${AppConstants.reflectionsEndpoint}$reflectionId/');
    final data = ApiService.handleResponse(response);
    return DailyReflection.fromJson(data);
  }

  // Get reflections by specific date
  static Future<ReflectionsByDateResponse> getReflectionsByDate(DateTime date) async {
    final dateStr = AppHelpers.formatDate(date);
    final response = await ApiService.get('${AppConstants.reflectionsEndpoint}by-date/?date=$dateStr');
    final data = ApiService.handleResponse(response);
    return ReflectionsByDateResponse.fromJson(data);
  }

  // Get reflections for specific habit
  static Future<List<DailyReflection>> getReflectionsByHabit(int habitId) async {
    final response = await ApiService.get('${AppConstants.reflectionsEndpoint}by-habit/$habitId/');
    final data = ApiService.handleResponse(response);
    
    if (data is List) {
      return data.map((reflectionJson) => DailyReflection.fromJson(reflectionJson as Map<String, dynamic>)).toList();
    }
    
    throw ApiException(
      message: 'Invalid response format for habit reflections',
      statusCode: response.statusCode,
    );
  }

  // Update existing reflection
  static Future<DailyReflection> updateReflection(int reflectionId, Map<String, dynamic> updates) async {
    final response = await ApiService.patch(
      '${AppConstants.reflectionsEndpoint}$reflectionId/',
      body: updates,
    );
    
    final data = ApiService.handleResponse(response);
    return DailyReflection.fromJson(data);
  }

  // Delete reflection
  static Future<void> deleteReflection(int reflectionId) async {
    final response = await ApiService.delete('${AppConstants.reflectionsEndpoint}$reflectionId/');
    ApiService.handleResponse(response);
  }

  // Get recent reflections (last 7 days)
  static Future<List<DailyReflection>> getRecentReflections({int days = 7}) async {
    final reflections = await getAllReflections();
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    return reflections.where((reflection) => reflection.date.isAfter(cutoffDate)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // Get reflection statistics
  static Future<ReflectionStats> getReflectionStats({int days = 30}) async {
    final reflections = await getAllReflections();
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final recentReflections = reflections.where((r) => r.date.isAfter(cutoffDate)).toList();
    
    if (recentReflections.isEmpty) {
      return ReflectionStats.empty();
    }
    
    final totalMood = recentReflections.fold(0, (sum, r) => sum + r.mood);
    final averageMood = totalMood / recentReflections.length;
    
    final goalsAchievedCount = recentReflections.where((r) => r.goalsAchieved).length;
    final goalsAchievedRate = goalsAchievedCount / recentReflections.length;
    
    // Calculate mood distribution
    final moodDistribution = <int, int>{};
    for (int i = 1; i <= 5; i++) {
      moodDistribution[i] = recentReflections.where((r) => r.mood == i).length;
    }
    
    // Calculate streak
    int currentStreak = 0;
    final today = DateTime.now();
    for (int i = 0; i < days; i++) {
      final checkDate = today.subtract(Duration(days: i));
      final hasReflection = recentReflections.any((r) => 
        r.date.year == checkDate.year &&
        r.date.month == checkDate.month &&
        r.date.day == checkDate.day
      );
      
      if (hasReflection) {
        currentStreak++;
      } else {
        break;
      }
    }
    
    return ReflectionStats(
      totalReflections: recentReflections.length,
      averageMood: averageMood,
      goalsAchievedRate: goalsAchievedRate,
      currentStreak: currentStreak,
      moodDistribution: moodDistribution,
      days: days,
    );
  }

  // Check if reflection exists for date and habit
  static Future<bool> hasReflectionForDate(int habitId, DateTime date) async {
    try {
      final reflections = await getReflectionsByDate(date);
      return reflections.reflections.any((r) => r.habit.id == habitId);
    } catch (e) {
      return false;
    }
  }

  // Get reflection for specific habit and date
  static Future<DailyReflection?> getReflectionForHabitAndDate(int habitId, DateTime date) async {
    try {
      final reflections = await getReflectionsByDate(date);
      return reflections.reflections.firstWhere(
        (r) => r.habit.id == habitId,
        orElse: () => throw StateError('Not found'),
      );
    } catch (e) {
      return null;
    }
  }

  // Get habits with reflections for a specific date
  static Future<Map<int, DailyReflection>> getHabitsWithReflectionsForDate(DateTime date) async {
    final reflections = await getReflectionsByDate(date);
    final habitReflections = <int, DailyReflection>{};
    
    for (final reflection in reflections.reflections) {
      habitReflections[reflection.habit.id] = reflection;
    }
    
    return habitReflections;
  }

  // Get weekly summary (7 days)
  static Future<WeeklySummary> getWeeklySummary(DateTime startDate) async {
    final endDate = startDate.add(const Duration(days: 6));
    final reflections = await getAllReflections();
    
    final weekReflections = reflections.where((r) => 
      r.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
      r.date.isBefore(endDate.add(const Duration(days: 1)))
    ).toList();
    
    return WeeklySummary(
      startDate: startDate,
      endDate: endDate,
      reflections: weekReflections,
    );
  }

  // Search reflections by content
  static Future<List<DailyReflection>> searchReflections(String query) async {
    final reflections = await getAllReflections();
    
    if (query.isEmpty) {
      return reflections;
    }
    
    final lowercaseQuery = query.toLowerCase();
    return reflections.where((reflection) {
      return reflection.reflection.toLowerCase().contains(lowercaseQuery) ||
             (reflection.challengesFaced?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (reflection.lessonsLearned?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }
}

// Helper classes for reflection statistics
class ReflectionStats {
  final int totalReflections;
  final double averageMood;
  final double goalsAchievedRate;
  final int currentStreak;
  final Map<int, int> moodDistribution;
  final int days;

  ReflectionStats({
    required this.totalReflections,
    required this.averageMood,
    required this.goalsAchievedRate,
    required this.currentStreak,
    required this.moodDistribution,
    required this.days,
  });

  factory ReflectionStats.empty() {
    return ReflectionStats(
      totalReflections: 0,
      averageMood: 0.0,
      goalsAchievedRate: 0.0,
      currentStreak: 0,
      moodDistribution: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      days: 30,
    );
  }

  String get averageMoodText => AppHelpers.getMoodText(averageMood.round());
  String get averageMoodEmoji => AppHelpers.getMoodEmoji(averageMood.round());
  double get reflectionRate => totalReflections / days;
  int get goalsAchievedCount => (totalReflections * goalsAchievedRate).round();

  @override
  String toString() {
    return 'ReflectionStats(total: $totalReflections, avgMood: ${averageMood.toStringAsFixed(1)}, streak: $currentStreak)';
  }
}

class WeeklySummary {
  final DateTime startDate;
  final DateTime endDate;
  final List<DailyReflection> reflections;

  WeeklySummary({
    required this.startDate,
    required this.endDate,
    required this.reflections,
  });

  int get totalReflections => reflections.length;
  
  double get averageMood {
    if (reflections.isEmpty) return 0.0;
    final total = reflections.fold(0, (sum, r) => sum + r.mood);
    return total / reflections.length;
  }
  
  int get goalsAchievedCount => reflections.where((r) => r.goalsAchieved).length;
  
  double get goalsAchievedRate {
    if (reflections.isEmpty) return 0.0;
    return goalsAchievedCount / reflections.length;
  }
  
  Map<int, int> get reflectionsByDay {
    final byDay = <int, int>{};
    for (int i = 0; i < 7; i++) {
      final day = startDate.add(Duration(days: i));
      byDay[i] = reflections.where((r) => 
        r.date.year == day.year && 
        r.date.month == day.month && 
        r.date.day == day.day
      ).length;
    }
    return byDay;
  }

  @override
  String toString() {
    return 'WeeklySummary(${AppHelpers.formatDateDisplay(startDate)} - ${AppHelpers.formatDateDisplay(endDate)}, reflections: $totalReflections)';
  }
}
