import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/water_intake.dart';
import '../models/user_settings.dart';
import '../models/achievement.dart';

class DataService {
  static const String _waterIntakeKey = 'water_intake';
  static const String _userSettingsKey = 'user_settings';
  static const String _achievementsKey = 'achievements';

  static Future<List<WaterIntake>> getWaterIntakeHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_waterIntakeKey);

    if (data == null) return [];

    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((json) => WaterIntake.fromJson(json)).toList();
  }

  static Future<void> saveWaterIntake(WaterIntake intake) async {
    final prefs = await SharedPreferences.getInstance();
    final List<WaterIntake> history = await getWaterIntakeHistory();

    history.add(intake);

    final List<Map<String, dynamic>> jsonList = history
        .map((intake) => intake.toJson())
        .toList();

    await prefs.setString(_waterIntakeKey, json.encode(jsonList));
  }

  static Future<void> deleteWaterIntake(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<WaterIntake> history = await getWaterIntakeHistory();

    history.removeWhere((intake) => intake.id == id);

    final List<Map<String, dynamic>> jsonList = history
        .map((intake) => intake.toJson())
        .toList();

    await prefs.setString(_waterIntakeKey, json.encode(jsonList));
  }

  static Future<UserSettings> getUserSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_userSettingsKey);

    if (data == null) return UserSettings();

    final Map<String, dynamic> json = jsonDecode(data);
    return UserSettings.fromJson(json);
  }

  static Future<void> saveUserSettings(UserSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userSettingsKey, json.encode(settings.toJson()));
  }

  static Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_achievementsKey);

    if (data == null) return _getDefaultAchievements();

    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((json) => Achievement.fromJson(json)).toList();
  }

  static Future<void> saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> jsonList = achievements
        .map((achievement) => achievement.toJson())
        .toList();

    await prefs.setString(_achievementsKey, json.encode(jsonList));
  }

  static List<Achievement> _getDefaultAchievements() {
    return [
      Achievement(
        id: 'first_drink',
        title: 'Khởi đầu tốt',
        description: 'Uống ly nước đầu tiên',
        icon: '🥤',
        target: 1,
      ),
      Achievement(
        id: 'daily_goal',
        title: 'Mục tiêu hàng ngày',
        description: 'Đạt mục tiêu uống nước trong 1 ngày',
        icon: '🎯',
        target: 1,
      ),
      Achievement(
        id: 'weekly_streak',
        title: 'Tuần thành công',
        description: 'Đạt mục tiêu 7 ngày liên tiếp',
        icon: '📅',
        target: 7,
      ),
      Achievement(
        id: 'monthly_champion',
        title: 'Vô địch tháng',
        description: 'Đạt mục tiêu 30 ngày liên tiếp',
        icon: '🏆',
        target: 30,
      ),
      Achievement(
        id: 'hydration_master',
        title: 'Bậc thầy hydrat',
        description: 'Uống 10,000ml trong 1 ngày',
        icon: '💧',
        target: 10000,
      ),
    ];
  }

  static Future<int> getTodayWaterIntake() async {
    final history = await getWaterIntakeHistory();
    final today = DateTime.now();

    return history
            .where(
              (intake) =>
                  intake.dateTime.year == today.year &&
                  intake.dateTime.month == today.month &&
                  intake.dateTime.day == today.day,
            )
            .fold(0, (sum, intake) => sum + intake.amount)
        as int;
  }

  static Future<List<WaterIntake>> getWeeklyWaterIntake() async {
    final history = await getWaterIntakeHistory();
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    return history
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
