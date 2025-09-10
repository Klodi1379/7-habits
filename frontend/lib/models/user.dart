class User {
  final int id;
  final String username;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? avatar;
  final int streakDays;
  final int points;
  final List<String> badges;
  final DateTime dateJoined;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.firstName,
    this.lastName,
    this.bio,
    this.avatar,
    required this.streakDays,
    required this.points,
    required this.badges,
    required this.dateJoined,
    this.lastLogin,
  });

  // Factory constructor to create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      bio: json['bio'],
      avatar: json['avatar'],
      streakDays: json['streak_days'] ?? 0,
      points: json['points'] ?? 0,
      badges: List<String>.from(json['badges'] ?? []),
      dateJoined: DateTime.parse(json['date_joined']),
      lastLogin: json['last_login'] != null 
          ? DateTime.parse(json['last_login']) 
          : null,
    );
  }

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'bio': bio,
      'avatar': avatar,
      'streak_days': streakDays,
      'points': points,
      'badges': badges,
      'date_joined': dateJoined.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
    };
  }

  // Utility methods
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    }
    return username;
  }

  String get initials {
    if (firstName != null && firstName!.isNotEmpty && lastName != null && lastName!.isNotEmpty) {
      return '${firstName![0]}${lastName![0]}'.toUpperCase();
    } else if (firstName != null && firstName!.isNotEmpty) {
      return firstName![0].toUpperCase();
    } else if (username.isNotEmpty) {
      return username[0].toUpperCase();
    }
    return 'U'; // fallback
  }

  bool get hasAvatar => avatar != null && avatar!.isNotEmpty;

  // Copy with method for updating user data
  User copyWith({
    int? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? bio,
    String? avatar,
    int? streakDays,
    int? points,
    List<String>? badges,
    DateTime? dateJoined,
    DateTime? lastLogin,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      bio: bio ?? this.bio,
      avatar: avatar ?? this.avatar,
      streakDays: streakDays ?? this.streakDays,
      points: points ?? this.points,
      badges: badges ?? this.badges,
      dateJoined: dateJoined ?? this.dateJoined,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, email: $email, streakDays: $streakDays, points: $points)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// User registration model
class UserRegistration {
  final String username;
  final String email;
  final String password;
  final String passwordConfirm;
  final String? firstName;
  final String? lastName;

  UserRegistration({
    required this.username,
    required this.email,
    required this.password,
    required this.passwordConfirm,
    this.firstName,
    this.lastName,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'password_confirm': passwordConfirm,
      'first_name': firstName,
      'last_name': lastName,
    };
  }
}

// User login model
class UserLogin {
  final String username;
  final String password;

  UserLogin({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

// User stats model
class UserStats {
  final int streakDays;
  final int points;
  final List<String> badges;
  final int totalReflections;
  final int habitsInProgress;
  final double averageMood;
  final double currentLevel;

  UserStats({
    required this.streakDays,
    required this.points,
    required this.badges,
    required this.totalReflections,
    required this.habitsInProgress,
    required this.averageMood,
    required this.currentLevel,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      streakDays: json['streak_days'] ?? 0,
      points: json['points'] ?? 0,
      badges: List<String>.from(json['badges'] ?? []),
      totalReflections: json['total_reflections'] ?? 0,
      habitsInProgress: json['habits_in_progress'] ?? 0,
      averageMood: (json['average_mood'] ?? 0.0).toDouble(),
      currentLevel: (json['current_level'] ?? 0.0).toDouble(),
    );
  }

  @override
  String toString() {
    return 'UserStats(streakDays: $streakDays, points: $points, totalReflections: $totalReflections)';
  }
}
