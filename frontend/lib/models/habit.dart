class Habit {
  final int id;
  final String name;
  final String description;
  final int order;
  final String icon;
  final String color;
  final String? quote;
  final List<String> tips;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserHabitProgress? userProgress;

  Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.order,
    required this.icon,
    required this.color,
    this.quote,
    required this.tips,
    required this.createdAt,
    required this.updatedAt,
    this.userProgress,
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      order: json['order'],
      icon: json['icon'],
      color: json['color'],
      quote: json['quote'],
      tips: List<String>.from(json['tips'] ?? []),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      userProgress: json['user_progress'] != null 
          ? UserHabitProgress.fromJson(json['user_progress'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'order': order,
      'icon': icon,
      'color': color,
      'quote': quote,
      'tips': tips,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'user_progress': userProgress?.toJson(),
    };
  }

  // Utility methods
  String get displayName => '$order. $name';
  
  bool get hasProgress => userProgress != null;
  
  int get currentLevel => userProgress?.level ?? 1;
  
  String get levelDisplay => userProgress?.levelDisplay ?? 'Beginner';
  
  int get totalReflections => userProgress?.totalReflections ?? 0;

  Habit copyWith({
    int? id,
    String? name,
    String? description,
    int? order,
    String? icon,
    String? color,
    String? quote,
    List<String>? tips,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserHabitProgress? userProgress,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      order: order ?? this.order,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      quote: quote ?? this.quote,
      tips: tips ?? this.tips,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userProgress: userProgress ?? this.userProgress,
    );
  }

  @override
  String toString() {
    return 'Habit(id: $id, name: $name, order: $order, level: $currentLevel)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Habit && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class UserHabitProgress {
  final int level;
  final String levelDisplay;
  final int totalReflections;
  final DateTime? lastPracticed;

  UserHabitProgress({
    required this.level,
    required this.levelDisplay,
    required this.totalReflections,
    this.lastPracticed,
  });

  factory UserHabitProgress.fromJson(Map<String, dynamic> json) {
    return UserHabitProgress(
      level: json['level'],
      levelDisplay: json['level_display'],
      totalReflections: json['total_reflections'] ?? 0,
      lastPracticed: json['last_practiced'] != null
          ? DateTime.parse(json['last_practiced'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'level_display': levelDisplay,
      'total_reflections': totalReflections,
      'last_practiced': lastPracticed?.toIso8601String(),
    };
  }

  // Utility methods
  double get progressPercentage {
    // Calculate progress percentage based on level (1-5)
    return (level - 1) / 4.0; // 0.0 to 1.0
  }

  bool get isPracticedToday {
    if (lastPracticed == null) return false;
    final today = DateTime.now();
    return lastPracticed!.year == today.year &&
           lastPracticed!.month == today.month &&
           lastPracticed!.day == today.day;
  }

  String get nextLevelText {
    if (level >= 5) return 'Mastered';
    
    final nextLevel = level + 1;
    switch (nextLevel) {
      case 2: return 'Developing';
      case 3: return 'Practicing';
      case 4: return 'Advanced';
      case 5: return 'Master';
      default: return 'Next Level';
    }
  }

  int get reflectionsToNextLevel {
    switch (level) {
      case 1: return 5 - totalReflections;
      case 2: return 15 - totalReflections;
      case 3: return 30 - totalReflections;
      case 4: return 50 - totalReflections;
      default: return 0;
    }
  }

  @override
  String toString() {
    return 'UserHabitProgress(level: $level, totalReflections: $totalReflections)';
  }
}
