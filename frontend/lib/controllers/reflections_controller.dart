import 'package:get/get.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/helpers.dart';

class ReflectionsController extends GetxController {
  // Observable state
  final RxList<DailyReflection> _reflections = <DailyReflection>[].obs;
  final RxBool _isLoading = false.obs;
  final RxBool _isCreating = false.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;
  final Rx<ReflectionStats?> _stats = Rx<ReflectionStats?>(null);
  final RxMap<int, DailyReflection> _todayReflections = <int, DailyReflection>{}.obs;

  // Getters
  List<DailyReflection> get reflections => _reflections;
  bool get isLoading => _isLoading.value;
  bool get isCreating => _isCreating.value;
  DateTime get selectedDate => _selectedDate.value;
  ReflectionStats? get stats => _stats.value;
  Map<int, DailyReflection> get todayReflections => _todayReflections;

  // Filtered reflections for selected date
  List<DailyReflection> get reflectionsForSelectedDate {
    return _reflections.where((reflection) {
      return reflection.date.year == _selectedDate.value.year &&
             reflection.date.month == _selectedDate.value.month &&
             reflection.date.day == _selectedDate.value.day;
    }).toList();
  }

  // Recent reflections (last 7 days)
  List<DailyReflection> get recentReflections {
    final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
    return _reflections
        .where((r) => r.date.isAfter(cutoffDate))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  void onInit() {
    super.onInit();
    loadReflections();
    loadTodayReflections();
    loadStats();
  }

  // Load all reflections
  Future<void> loadReflections() async {
    try {
      _isLoading.value = true;
      
      final reflections = await ReflectionsService.getAllReflections();
      _reflections.assignAll(reflections);
      
      AppHelpers.debugPrint('Loaded ${reflections.length} reflections');
    } catch (e) {
      AppHelpers.showError('Failed to load reflections: ${e.toString()}');
      AppHelpers.debugPrint('Load reflections error: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  // Load reflections for today
  Future<void> loadTodayReflections() async {
    try {
      final today = DateTime.now();
      final todayReflections = await ReflectionsService.getHabitsWithReflectionsForDate(today);
      _todayReflections.assignAll(todayReflections);
    } catch (e) {
      AppHelpers.debugPrint('Failed to load today reflections: $e');
    }
  }

  // Load reflection statistics
  Future<void> loadStats({int days = 30}) async {
    try {
      final stats = await ReflectionsService.getReflectionStats(days: days);
      _stats.value = stats;
    } catch (e) {
      AppHelpers.debugPrint('Failed to load reflection stats: $e');
    }
  }

  // Create new reflection
  Future<bool> createReflection({
    required int habitId,
    required String reflection,
    required int mood,
    required bool goalsAchieved,
    String? challengesFaced,
    String? lessonsLearned,
    DateTime? date,
  }) async {
    try {
      _isCreating.value = true;
      
      final request = CreateReflectionRequest(
        habitId: habitId,
        date: date ?? DateTime.now(),
        reflection: reflection,
        mood: mood,
        goalsAchieved: goalsAchieved,
        challengesFaced: challengesFaced,
        lessonsLearned: lessonsLearned,
      );

      final newReflection = await ReflectionsService.createReflection(request);
      
      // Add to local state
      _reflections.insert(0, newReflection);
      
      // Update today's reflections if it's for today
      final reflectionDate = newReflection.date;
      final today = DateTime.now();
      
      if (reflectionDate.year == today.year &&
          reflectionDate.month == today.month &&
          reflectionDate.day == today.day) {
        _todayReflections[habitId] = newReflection;
      }
      
      // Refresh stats
      await loadStats();
      
      AppHelpers.showSuccess('Reflection saved successfully!');
      return true;
    } catch (e) {
      AppHelpers.showError('Failed to save reflection: ${e.toString()}');
      return false;
    } finally {
      _isCreating.value = false;
    }
  }

  // Update existing reflection
  Future<bool> updateReflection(
    int reflectionId,
    Map<String, dynamic> updates,
  ) async {
    try {
      _isLoading.value = true;
      
      final updatedReflection = await ReflectionsService.updateReflection(
        reflectionId,
        updates,
      );
      
      // Update in local state
      final index = _reflections.indexWhere((r) => r.id == reflectionId);
      if (index != -1) {
        _reflections[index] = updatedReflection;
      }
      
      // Update today's reflections if applicable
      final habitId = updatedReflection.habit.id;
      if (_todayReflections.containsKey(habitId) && 
          _todayReflections[habitId]!.id == reflectionId) {
        _todayReflections[habitId] = updatedReflection;
      }
      
      AppHelpers.showSuccess('Reflection updated successfully!');
      return true;
    } catch (e) {
      AppHelpers.showError('Failed to update reflection: ${e.toString()}');
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Delete reflection
  Future<bool> deleteReflection(int reflectionId) async {
    try {
      await ReflectionsService.deleteReflection(reflectionId);
      
      // Remove from local state
      _reflections.removeWhere((r) => r.id == reflectionId);
      
      // Remove from today's reflections if applicable
      _todayReflections.removeWhere((key, value) => value.id == reflectionId);
      
      // Refresh stats
      await loadStats();
      
      AppHelpers.showSuccess('Reflection deleted successfully');
      return true;
    } catch (e) {
      AppHelpers.showError('Failed to delete reflection: ${e.toString()}');
      return false;
    }
  }

  // Get reflections for specific date
  Future<void> loadReflectionsForDate(DateTime date) async {
    try {
      _selectedDate.value = date;
      // The filtered list will automatically update due to reactive programming
    } catch (e) {
      AppHelpers.debugPrint('Failed to load reflections for date: $e');
    }
  }

  // Get reflections for specific habit
  Future<List<DailyReflection>> getReflectionsForHabit(int habitId) async {
    try {
      return await ReflectionsService.getReflectionsByHabit(habitId);
    } catch (e) {
      AppHelpers.debugPrint('Failed to load habit reflections: $e');
      return [];
    }
  }

  // Check if reflection exists for habit and date
  bool hasReflectionForHabitAndDate(int habitId, DateTime date) {
    return _reflections.any((reflection) =>
      reflection.habit.id == habitId &&
      reflection.date.year == date.year &&
      reflection.date.month == date.month &&
      reflection.date.day == date.day
    );
  }

  // Get reflection for habit and date
  DailyReflection? getReflectionForHabitAndDate(int habitId, DateTime date) {
    try {
      return _reflections.firstWhere((reflection) =>
        reflection.habit.id == habitId &&
        reflection.date.year == date.year &&
        reflection.date.month == date.month &&
        reflection.date.day == date.day
      );
    } catch (e) {
      return null;
    }
  }

  // Get today's completion status for all habits
  Map<int, bool> getTodayCompletionStatus(List<Habit> habits) {
    final today = DateTime.now();
    final completionStatus = <int, bool>{};
    
    for (final habit in habits) {
      completionStatus[habit.id] = hasReflectionForHabitAndDate(habit.id, today);
    }
    
    return completionStatus;
  }

  // Get weekly summary
  Future<WeeklySummary> getWeeklySummary(DateTime startDate) async {
    try {
      return await ReflectionsService.getWeeklySummary(startDate);
    } catch (e) {
      AppHelpers.debugPrint('Failed to load weekly summary: $e');
      return WeeklySummary(
        startDate: startDate,
        endDate: startDate.add(const Duration(days: 6)),
        reflections: [],
      );
    }
  }

  // Search reflections
  List<DailyReflection> searchReflections(String query) {
    if (query.isEmpty) return _reflections;
    
    final lowercaseQuery = query.toLowerCase();
    return _reflections.where((reflection) {
      return reflection.reflection.toLowerCase().contains(lowercaseQuery) ||
             (reflection.challengesFaced?.toLowerCase().contains(lowercaseQuery) ?? false) ||
             (reflection.lessonsLearned?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }

  // Get average mood for period
  double getAverageMoodForPeriod(int days) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final periodReflections = _reflections.where((r) => r.date.isAfter(cutoffDate)).toList();
    
    if (periodReflections.isEmpty) return 0.0;
    
    final totalMood = periodReflections.fold(0, (sum, r) => sum + r.mood);
    return totalMood / periodReflections.length;
  }

  // Get streak count (consecutive days with reflections)
  int getCurrentStreak() {
    if (_reflections.isEmpty) return 0;
    
    int streak = 0;
    final today = DateTime.now();
    
    for (int i = 0; i < 365; i++) { // Check up to a year
      final checkDate = today.subtract(Duration(days: i));
      final hasReflection = _reflections.any((r) =>
        r.date.year == checkDate.year &&
        r.date.month == checkDate.month &&
        r.date.day == checkDate.day
      );
      
      if (hasReflection) {
        streak++;
      } else {
        break;
      }
    }
    
    return streak;
  }

  // Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      loadReflections(),
      loadTodayReflections(),
      loadStats(),
    ]);
  }

  // Set selected date
  void setSelectedDate(DateTime date) {
    _selectedDate.value = date;
  }

  // Get motivational message based on recent activity
  String getMotivationalMessage() {
    final streak = getCurrentStreak();
    final todayCount = _todayReflections.length;
    
    if (streak >= 30) {
      return "🏆 Amazing! ${streak} day streak! You're building incredible consistency!";
    } else if (streak >= 7) {
      return "🔥 Great streak! $streak days of reflection. Keep it going!";
    } else if (streak >= 3) {
      return "💪 Building momentum! $streak days strong!";
    } else if (todayCount > 0) {
      return "⭐ Good work today! You've reflected on $todayCount habit(s).";
    } else {
      return "🌟 Ready to reflect? Start your journey of self-discovery today!";
    }
  }
}
