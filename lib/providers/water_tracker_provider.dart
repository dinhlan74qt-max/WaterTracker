import 'package:flutter/material.dart';
import '../models/water_intake.dart';
import '../models/user_settings.dart';
import '../models/achievement.dart';
import '../services/data_service.dart';
import '../services/notification_service.dart';

class WaterTrackerProvider extends ChangeNotifier {
  List<WaterIntake> _waterIntakeHistory = []; // lịch sử uống nước
  UserSettings _userSettings = UserSettings(); // cài đặt người dùng
  List<Achievement> _achievements = []; // thành tựu
  int _todayIntake = 0; // số lượng nước uống hôm nay
  bool _isLoading = true; // trạng thái loading

  // Getters
  List<WaterIntake> get waterIntakeHistory => _waterIntakeHistory;
  UserSettings get userSettings => _userSettings;
  List<Achievement> get achievements => _achievements;
  int get todayIntake => _todayIntake;
  bool get isLoading => _isLoading;

  int get remainingGoal =>
      _userSettings.dailyGoal - _todayIntake; // số lượng nước cần uống

  // phần trăm tiến trình
  double get progressPercentage => _userSettings.dailyGoal > 0
      ? (_todayIntake / _userSettings.dailyGoal).clamp(0.0, 1.0)
      : 0.0;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await NotificationService.initialize();

      _waterIntakeHistory = await DataService.getWaterIntakeHistory();
      _userSettings = await DataService.getUserSettings();
      _achievements = await DataService.getAchievements();
      _todayIntake = await DataService.getTodayWaterIntake();

      // Schedule notifications if enabled
      if (_userSettings.notificationsEnabled) {
        await NotificationService.scheduleReminders(_userSettings);
      }
    } catch (e) {
      debugPrint('Error initializing app: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addWaterIntake(int amount, {String? note}) async {
    final intake = WaterIntake(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateTime: DateTime.now(),
      amount: amount,
      note: note,
    );

    await DataService.saveWaterIntake(intake);
    _waterIntakeHistory.add(intake);
    _todayIntake += amount;

    // Check for achievements
    await _checkAchievements();

    notifyListeners();
  }

  Future<void> deleteWaterIntake(String id) async {
    final intake = _waterIntakeHistory.firstWhere((i) => i.id == id);

    await DataService.deleteWaterIntake(id);
    _waterIntakeHistory.removeWhere((i) => i.id == id);

    // Update today's intake if the deleted intake was from today
    final today = DateTime.now();
    if (intake.dateTime.year == today.year &&
        intake.dateTime.month == today.month &&
        intake.dateTime.day == today.day) {
      _todayIntake -= intake.amount;
    }

    notifyListeners();
  }

  Future<void> updateUserSettings(UserSettings newSettings) async {
    _userSettings = newSettings;
    await DataService.saveUserSettings(_userSettings);

    // Update notifications
    if (_userSettings.notificationsEnabled) {
      await NotificationService.scheduleReminders(_userSettings);
    } else {
      await NotificationService.cancelAllReminders();
    }

    notifyListeners();
  }

  Future<void> _checkAchievements() async {
    bool updated = false;

    for (int i = 0; i < _achievements.length; i++) {
      final achievement = _achievements[i];

      if (achievement.isUnlocked) continue;

      bool shouldUnlock = false;

      switch (achievement.id) {
        case 'first_drink':
          shouldUnlock = _waterIntakeHistory.isNotEmpty;
          break;
        case 'daily_goal':
          shouldUnlock = _todayIntake >= _userSettings.dailyGoal;
          break;
        case 'weekly_streak':
          shouldUnlock = await _checkWeeklyStreak();
          break;
        case 'monthly_champion':
          shouldUnlock = await _checkMonthlyStreak();
          break;
        case 'hydration_master':
          shouldUnlock = _todayIntake >= 10000;
          break;
      }

      if (shouldUnlock) {
        _achievements[i] = achievement.copyWith(
          isUnlocked: true,
          unlockedDate: DateTime.now(),
          progress: achievement.target,
        );
        updated = true;

        // Show achievement notification
        await NotificationService.showAchievementNotification(
          achievement.title,
          achievement.description,
        );
      }
    }

    if (updated) {
      await DataService.saveAchievements(_achievements);
      notifyListeners();
    }
  }

  Future<bool> _checkWeeklyStreak() async {
    final now = DateTime.now();
    int streak = 0;

    for (int i = 0; i < 7; i++) {
      final checkDate = now.subtract(Duration(days: i));
      final dayIntake = _waterIntakeHistory
          .where(
            (intake) =>
                intake.dateTime.year == checkDate.year &&
                intake.dateTime.month == checkDate.month &&
                intake.dateTime.day == checkDate.day,
          )
          .fold(0, (sum, intake) => sum + intake.amount);

      if (dayIntake >= _userSettings.dailyGoal) {
        streak++;
      } else {
        break;
      }
    }

    return streak >= 7;
  }

  Future<bool> _checkMonthlyStreak() async {
    final now = DateTime.now();
    int streak = 0;

    for (int i = 0; i < 30; i++) {
      final checkDate = now.subtract(Duration(days: i));
      final dayIntake = _waterIntakeHistory
          .where(
            (intake) =>
                intake.dateTime.year == checkDate.year &&
                intake.dateTime.month == checkDate.month &&
                intake.dateTime.day == checkDate.day,
          )
          .fold(0, (sum, intake) => sum + intake.amount);

      if (dayIntake >= _userSettings.dailyGoal) {
        streak++;
      } else {
        break;
      }
    }

    return streak >= 30;
  }

  List<WaterIntake> getTodayIntakes() {
    final today = DateTime.now();
    return _waterIntakeHistory
        .where(
          (intake) =>
              intake.dateTime.year == today.year &&
              intake.dateTime.month == today.month &&
              intake.dateTime.day == today.day,
        )
        .toList();
  }

  List<WaterIntake> getWeeklyIntakes() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    return _waterIntakeHistory
        .where(
          (intake) =>
              intake.dateTime.isAfter(
                weekStart.subtract(const Duration(days: 1)),
              ) &&
              intake.dateTime.isBefore(now.add(const Duration(days: 1))),
        )
        .toList();
  }
}
