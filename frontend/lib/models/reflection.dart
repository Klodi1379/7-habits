import 'habit.dart';

class DailyReflection {
  final int id;
  final Habit habit;
  final DateTime date;
  final String reflection;
  final int mood;
  final String moodDisplay;
  final String moodEmoji;
  final bool goalsAchieved;
  final String? challengesFaced;
  final String? lessonsLearned;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyReflection({
    required this.id,
    required this.habit,
    required this.date,
    required this.reflection,
    required this.mood,
    required this.moodDisplay,
    required this.moodEmoji,
    required this.goalsAchieved,
    this.challengesFaced,
    this.lessonsLearned,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyReflection.fromJson(Map<String, dynamic> json) {
    return DailyReflection(
      id: json['id'],
      habit: Habit.fromJson(json['habit']),
      date: DateTime.parse(json['date']),
      reflection: json['reflection'],
      mood: json['mood'],
      moodDisplay: json['mood_display'],
      moodEmoji: json['mood_emoji'],
      goalsAchieved: json['goals_achieved'] ?? false,
      challengesFaced: json['challenges_faced'],
      lessonsLearned: json['lessons_learned'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'habit': habit.toJson(),
      'date': date.toIso8601String().split('T')[0], // Only date part
      'reflection': reflection,
      'mood': mood,
      'mood_display': moodDisplay,
      'mood_emoji': moodEmoji,
      'goals_achieved': goalsAchieved,
      'challenges_faced': challengesFaced,
      'lessons_learned': lessonsLearned,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Utility methods
  bool get isPositiveMood => mood >= 4;
  
  bool get hasDetails => challengesFaced != null || lessonsLearned != null;
  
  String get dateDisplay {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reflectionDate = DateTime(date.year, date.month, date.day);
    
    if (reflectionDate == today) {
      return 'Today';
    } else if (reflectionDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  DailyReflection copyWith({
    int? id,
    Habit? habit,
    DateTime? date,
    String? reflection,
    int? mood,
    String? moodDisplay,
    String? moodEmoji,
    bool? goalsAchieved,
    String? challengesFaced,
    String? lessonsLearned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyReflection(
      id: id ?? this.id,
      habit: habit ?? this.habit,
      date: date ?? this.date,
      reflection: reflection ?? this.reflection,
      mood: mood ?? this.mood,
      moodDisplay: moodDisplay ?? this.moodDisplay,
      moodEmoji: moodEmoji ?? this.moodEmoji,
      goalsAchieved: goalsAchieved ?? this.goalsAchieved,
      challengesFaced: challengesFaced ?? this.challengesFaced,
      lessonsLearned: lessonsLearned ?? this.lessonsLearned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'DailyReflection(id: $id, habit: ${habit.name}, date: $date, mood: $mood)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailyReflection && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Model for creating new reflections
class CreateReflectionRequest {
  final int habitId;
  final DateTime date;
  final String reflection;
  final int mood;
  final bool goalsAchieved;
  final String? challengesFaced;
  final String? lessonsLearned;

  CreateReflectionRequest({
    required this.habitId,
    required this.date,
    required this.reflection,
    required this.mood,
    required this.goalsAchieved,
    this.challengesFaced,
    this.lessonsLearned,
  });

  Map<String, dynamic> toJson() {
    return {
      'habit_id': habitId,
      'date': date.toIso8601String().split('T')[0], // Only date part
      'reflection': reflection,
      'mood': mood,
      'goals_achieved': goalsAchieved,
      'challenges_faced': challengesFaced,
      'lessons_learned': lessonsLearned,
    };
  }
}

// Model for reflections by date response
class ReflectionsByDateResponse {
  final DateTime date;
  final List<DailyReflection> reflections;
  final int count;

  ReflectionsByDateResponse({
    required this.date,
    required this.reflections,
    required this.count,
  });

  factory ReflectionsByDateResponse.fromJson(Map<String, dynamic> json) {
    return ReflectionsByDateResponse(
      date: DateTime.parse(json['date']),
      reflections: (json['reflections'] as List)
          .map((r) => DailyReflection.fromJson(r))
          .toList(),
      count: json['count'],
    );
  }

  bool get hasReflections => reflections.isNotEmpty;
  
  double get averageMood {
    if (reflections.isEmpty) return 0.0;
    final total = reflections.fold(0, (sum, r) => sum + r.mood);
    return total / reflections.length;
  }

  int get completedGoalsCount {
    return reflections.where((r) => r.goalsAchieved).length;
  }

  @override
  String toString() {
    return 'ReflectionsByDateResponse(date: $date, count: $count)';
  }
}

// Weekly review model (for future implementation)
class WeeklyReview {
  final int id;
  final DateTime weekStartDate;
  final DateTime weekEndDate;
  final String overallReflection;
  final String? achievements;
  final String? areasForImprovement;
  final String? nextWeekGoals;
  final int overallMood;
  final DateTime createdAt;
  final DateTime updatedAt;

  WeeklyReview({
    required this.id,
    required this.weekStartDate,
    required this.weekEndDate,
    required this.overallReflection,
    this.achievements,
    this.areasForImprovement,
    this.nextWeekGoals,
    required this.overallMood,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WeeklyReview.fromJson(Map<String, dynamic> json) {
    return WeeklyReview(
      id: json['id'],
      weekStartDate: DateTime.parse(json['week_start_date']),
      weekEndDate: DateTime.parse(json['week_end_date']),
      overallReflection: json['overall_reflection'],
      achievements: json['achievements'],
      areasForImprovement: json['areas_for_improvement'],
      nextWeekGoals: json['next_week_goals'],
      overallMood: json['overall_mood'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'week_start_date': weekStartDate.toIso8601String().split('T')[0],
      'week_end_date': weekEndDate.toIso8601String().split('T')[0],
      'overall_reflection': overallReflection,
      'achievements': achievements,
      'areas_for_improvement': areasForImprovement,
      'next_week_goals': nextWeekGoals,
      'overall_mood': overallMood,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'WeeklyReview(id: $id, weekStart: $weekStartDate, mood: $overallMood)';
  }
}
