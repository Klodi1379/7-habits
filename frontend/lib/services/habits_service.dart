import '../models/models.dart';
import '../utils/constants.dart';
import 'api_service.dart';

class HabitsService {
  // Get all habits with user progress
  static Future<List<Habit>> getAllHabits() async {
    final response = await ApiService.get(AppConstants.habitsEndpoint);
    final data = ApiService.handleResponse(response);
    
    if (data is List) {
      return data.map((habitJson) => Habit.fromJson(habitJson as Map<String, dynamic>)).toList();
    }
    
    throw ApiException(
      message: 'Invalid response format for habits',
      statusCode: response.statusCode,
    );
  }

  // Get specific habit by ID
  static Future<Habit> getHabitById(int habitId) async {
    final response = await ApiService.get('${AppConstants.habitsEndpoint}$habitId/');
    final data = ApiService.handleResponse(response);
    return Habit.fromJson(data);
  }

  // Get user's progress for all habits
  static Future<List<UserHabitProgress>> getUserHabitProgress() async {
    final response = await ApiService.get('${AppConstants.habitsEndpoint}progress/');
    final data = ApiService.handleResponse(response);
    
    if (data is List) {
      return data.map((progressJson) => UserHabitProgress.fromJson(progressJson as Map<String, dynamic>)).toList();
    }
    
    throw ApiException(
      message: 'Invalid response format for habit progress',
      statusCode: response.statusCode,
    );
  }

  // Get user's progress for specific habit
  static Future<UserHabitProgress> getUserHabitProgressById(int habitId) async {
    final response = await ApiService.get('${AppConstants.habitsEndpoint}progress/$habitId/');
    final data = ApiService.handleResponse(response);
    return UserHabitProgress.fromJson(data);
  }

  // Initialize user habits (create progress entries for all habits)
  static Future<Map<String, dynamic>> initializeUserHabits() async {
    final response = await ApiService.post('${AppConstants.habitsEndpoint}initialize/');
    return ApiService.handleResponse(response);
  }

  // Get habits grouped by categories (if implemented)
  static Future<Map<String, List<Habit>>> getHabitsByCategory() async {
    final habits = await getAllHabits();
    
    // Group habits by their characteristics for better organization
    final Map<String, List<Habit>> categorized = {
      'Personal Victory': [], // Habits 1-3
      'Public Victory': [],   // Habits 4-6
      'Renewal': [],          // Habit 7
    };
    
    for (final habit in habits) {
      if (habit.order <= 3) {
        categorized['Personal Victory']!.add(habit);
      } else if (habit.order <= 6) {
        categorized['Public Victory']!.add(habit);
      } else {
        categorized['Renewal']!.add(habit);
      }
    }
    
    return categorized;
  }

  // Get user's favorite/most practiced habits
  static Future<List<Habit>> getFavoriteHabits({int limit = 3}) async {
    final habits = await getAllHabits();
    
    // Sort habits by total reflections (most practiced first)
    habits.sort((a, b) {
      final aReflections = a.userProgress?.totalReflections ?? 0;
      final bReflections = b.userProgress?.totalReflections ?? 0;
      return bReflections.compareTo(aReflections);
    });
    
    return habits.take(limit).toList();
  }

  // Get habits that need attention (low reflection count)
  static Future<List<Habit>> getHabitsNeedingAttention({int limit = 3}) async {
    final habits = await getAllHabits();
    
    // Sort habits by total reflections (least practiced first)
    habits.sort((a, b) {
      final aReflections = a.userProgress?.totalReflections ?? 0;
      final bReflections = b.userProgress?.totalReflections ?? 0;
      return aReflections.compareTo(bReflections);
    });
    
    return habits.take(limit).toList();
  }

  // Get overall progress statistics
  static Future<HabitProgressStats> getProgressStats() async {
    final habits = await getAllHabits();
    
    int totalReflections = 0;
    int totalLevels = 0;
    int mastered = 0;
    int practiced = 0;
    
    for (final habit in habits) {
      final progress = habit.userProgress;
      if (progress != null) {
        totalReflections += progress.totalReflections;
        totalLevels += progress.level;
        
        if (progress.level >= 5) {
          mastered++;
        } else if (progress.totalReflections > 0) {
          practiced++;
        }
      }
    }
    
    return HabitProgressStats(
      totalHabits: habits.length,
      totalReflections: totalReflections,
      averageLevel: habits.isNotEmpty ? totalLevels / habits.length : 0.0,
      masteredHabits: mastered,
      practicedHabits: practiced,
      overallProgress: habits.isNotEmpty ? (totalLevels - habits.length) / (habits.length * 4) : 0.0,
    );
  }

  // Search habits by name or description
  static Future<List<Habit>> searchHabits(String query) async {
    final habits = await getAllHabits();
    
    if (query.isEmpty) {
      return habits;
    }
    
    final lowercaseQuery = query.toLowerCase();
    return habits.where((habit) {
      return habit.name.toLowerCase().contains(lowercaseQuery) ||
             habit.description.toLowerCase().contains(lowercaseQuery) ||
             habit.tips.any((tip) => tip.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  // Get habit recommendations based on user progress
  static Future<List<Habit>> getRecommendedHabits({int limit = 2}) async {
    final habits = await getAllHabits();
    
    // Recommend habits with lowest levels or that haven't been practiced recently
    habits.sort((a, b) {
      final aLevel = a.userProgress?.level ?? 1;
      final bLevel = b.userProgress?.level ?? 1;
      
      if (aLevel != bLevel) {
        return aLevel.compareTo(bLevel);
      }
      
      // If same level, prioritize by least recent practice
      final aPracticed = a.userProgress?.lastPracticed;
      final bPracticed = b.userProgress?.lastPracticed;
      
      if (aPracticed == null && bPracticed == null) return 0;
      if (aPracticed == null) return -1;
      if (bPracticed == null) return 1;
      
      return aPracticed.compareTo(bPracticed);
    });
    
    return habits.take(limit).toList();
  }
}

// Helper class for habit progress statistics
class HabitProgressStats {
  final int totalHabits;
  final int totalReflections;
  final double averageLevel;
  final int masteredHabits;
  final int practicedHabits;
  final double overallProgress; // 0.0 to 1.0

  HabitProgressStats({
    required this.totalHabits,
    required this.totalReflections,
    required this.averageLevel,
    required this.masteredHabits,
    required this.practicedHabits,
    required this.overallProgress,
  });

  int get unpracticedHabits => totalHabits - practicedHabits - masteredHabits;
  
  bool get hasProgress => totalReflections > 0;
  
  String get progressDescription {
    if (overallProgress >= 0.8) {
      return 'Excellent progress! You\'re mastering the habits.';
    } else if (overallProgress >= 0.6) {
      return 'Great work! Keep practicing consistently.';
    } else if (overallProgress >= 0.4) {
      return 'Good start! Focus on building daily habits.';
    } else if (overallProgress >= 0.2) {
      return 'You\'re on the right track. Stay consistent!';
    } else {
      return 'Begin your journey with small, daily actions.';
    }
  }

  @override
  String toString() {
    return 'HabitProgressStats(totalReflections: $totalReflections, averageLevel: $averageLevel, progress: ${(overallProgress * 100).toStringAsFixed(1)}%)';
  }
}
