import 'package:get/get.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/helpers.dart';

class HabitsController extends GetxController {
  // Observable state
  final RxList<Habit> _habits = <Habit>[].obs;
  final RxBool _isLoading = false.obs;
  final RxBool _isInitializing = false.obs;
  final Rx<HabitProgressStats?> _progressStats = Rx<HabitProgressStats?>(null);
  final RxString _searchQuery = ''.obs;

  // Getters
  List<Habit> get habits => _habits;
  bool get isLoading => _isLoading.value;
  bool get isInitializing => _isInitializing.value;
  HabitProgressStats? get progressStats => _progressStats.value;
  String get searchQuery => _searchQuery.value;

  // Filtered habits based on search
  List<Habit> get filteredHabits {
    if (_searchQuery.value.isEmpty) {
      return _habits;
    }
    final query = _searchQuery.value.toLowerCase();
    return _habits.where((habit) =>
      habit.name.toLowerCase().contains(query) ||
      habit.description.toLowerCase().contains(query)
    ).toList();
  }

  // Categorized habits
  Map<String, List<Habit>> get categorizedHabits {
    return {
      'Personal Victory': _habits.where((h) => h.order <= 3).toList(),
      'Public Victory': _habits.where((h) => h.order > 3 && h.order <= 6).toList(),
      'Renewal': _habits.where((h) => h.order > 6).toList(),
    };
  }

  // Recommended habits (lowest level or least practiced)
  List<Habit> get recommendedHabits {
    final sortedHabits = List<Habit>.from(_habits);
    sortedHabits.sort((a, b) {
      final aLevel = a.currentLevel;
      final bLevel = b.currentLevel;
      
      if (aLevel != bLevel) {
        return aLevel.compareTo(bLevel);
      }
      
      // If same level, sort by total reflections (least first)
      return a.totalReflections.compareTo(b.totalReflections);
    });
    
    return sortedHabits.take(3).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadHabits();
  }

  // Load all habits
  Future<void> loadHabits() async {
    try {
      _isLoading.value = true;
      
      final habits = await HabitsService.getAllHabits();
      _habits.assignAll(habits);
      
      // Load progress statistics
      await loadProgressStats();
      
      AppHelpers.debugPrint('Loaded ${habits.length} habits');
    } catch (e) {
      AppHelpers.showError('Failed to load habits: ${e.toString()}');
      AppHelpers.debugPrint('Load habits error: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  // Load progress statistics
  Future<void> loadProgressStats() async {
    try {
      final stats = await HabitsService.getProgressStats();
      _progressStats.value = stats;
    } catch (e) {
      AppHelpers.debugPrint('Failed to load progress stats: $e');
    }
  }

  // Get specific habit by ID
  Habit? getHabitById(int habitId) {
    try {
      return _habits.firstWhere((habit) => habit.id == habitId);
    } catch (e) {
      return null;
    }
  }

  // Search habits
  void searchHabits(String query) {
    _searchQuery.value = query;
  }

  // Clear search
  void clearSearch() {
    _searchQuery.value = '';
  }

  // Get next habit to practice (recommendation)
  Habit? getNextHabitToPractice() {
    if (_habits.isEmpty) return null;
    
    // Find habit with lowest level that hasn't been practiced today
    final today = DateTime.now();
    final unpracticedToday = _habits.where((habit) {
      final lastPracticed = habit.userProgress?.lastPracticed;
      if (lastPracticed == null) return true;
      
      return !(lastPracticed.year == today.year &&
               lastPracticed.month == today.month &&
               lastPracticed.day == today.day);
    }).toList();
    
    if (unpracticedToday.isEmpty) {
      // All habits practiced today, return the one with lowest level
      final sortedByLevel = List<Habit>.from(_habits);
      sortedByLevel.sort((a, b) => a.currentLevel.compareTo(b.currentLevel));
      return sortedByLevel.first;
    }
    
    // Sort unpracticed habits by level (lowest first)
    unpracticedToday.sort((a, b) => a.currentLevel.compareTo(b.currentLevel));
    return unpracticedToday.first;
  }

  // Get overall progress percentage
  double getOverallProgress() {
    if (_habits.isEmpty) return 0.0;
    
    final totalLevels = _habits.fold(0, (sum, habit) => sum + habit.currentLevel);
    final maxPossibleLevels = _habits.length * 5; // 5 is max level
    
    return (totalLevels - _habits.length) / (maxPossibleLevels - _habits.length);
  }

  // Get motivational message based on progress
  String getMotivationalMessage() {
    final progress = getOverallProgress();
    
    if (progress >= 0.8) {
      return "🌟 Outstanding progress! You're becoming highly effective!";
    } else if (progress >= 0.6) {
      return "💪 Great work! Keep building those effective habits!";
    } else if (progress >= 0.4) {
      return "🚀 You're making solid progress! Stay consistent!";
    } else if (progress >= 0.2) {
      return "🌱 Good start! Small daily actions lead to big changes!";
    } else {
      return "✨ Begin your journey to effectiveness! Start with one habit today.";
    }
  }
}
