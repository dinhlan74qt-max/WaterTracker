class UserSettings {
  final int dailyGoal; // mục tiêu hàng ngày
  final int glassSize; // in milliliters
  final bool notificationsEnabled;
  final List<int> reminderHours; // list of hours for reminders
  final String weight;
  final String activityLevel;
  final bool isFirstTime;

  UserSettings({
    this.dailyGoal = 2000,
    this.glassSize = 250,
    this.notificationsEnabled = true,
    this.reminderHours = const [9, 12, 15, 18, 21],
    this.weight = '70',
    this.activityLevel = 'moderate',
    this.isFirstTime = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'dailyGoal': dailyGoal,
      'glassSize': glassSize,
      'notificationsEnabled': notificationsEnabled,
      'reminderHours': reminderHours,
      'weight': weight,
      'activityLevel': activityLevel,
      'isFirstTime': isFirstTime,
    };
  }

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      dailyGoal: json['dailyGoal'] ?? 2000,
      glassSize: json['glassSize'] ?? 250,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      reminderHours: List<int>.from(
        json['reminderHours'] ?? [9, 12, 15, 18, 21],
      ),
      weight: json['weight'] ?? '70',
      activityLevel: json['activityLevel'] ?? 'moderate',
      isFirstTime: json['isFirstTime'] ?? true,
    );
  }

  UserSettings copyWith({
    int? dailyGoal,
    int? glassSize,
    bool? notificationsEnabled,
    List<int>? reminderHours,
    String? weight,
    String? activityLevel,
    bool? isFirstTime,
  }) {
    return UserSettings(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      glassSize: glassSize ?? this.glassSize,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderHours: reminderHours ?? this.reminderHours,
      weight: weight ?? this.weight,
      activityLevel: activityLevel ?? this.activityLevel,
      isFirstTime: isFirstTime ?? this.isFirstTime,
    );
  }
}
