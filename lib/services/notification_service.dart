import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/user_settings.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
  }

  static Future<void> scheduleReminders(UserSettings settings) async {
    if (!settings.notificationsEnabled) return;

    // Cancel existing notifications
    await _notificationsPlugin.cancelAll();

    // Schedule new notifications
    for (int hour in settings.reminderHours) {
      await _scheduleReminder(hour);
    }
  }

  static Future<void> _scheduleReminder(int hour) async {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour);

    // If the time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notificationsPlugin.zonedSchedule(
      hour, // Use hour as unique ID
      'Nhắc nhở uống nước 💧',
      'Đã đến lúc uống nước rồi! Hãy uống một ly nước để duy trì sức khỏe.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'water_reminder',
          'Nhắc nhở uống nước',
          channelDescription: 'Nhắc nhở bạn uống nước đúng giờ',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelAllReminders() async {
    await _notificationsPlugin.cancelAll();
  }

  static Future<void> showAchievementNotification(
    String title,
    String description,
  ) async {
    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Thành tích mới! 🏆',
      '$title: $description',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'achievement',
          'Thành tích',
          channelDescription: 'Thông báo thành tích mới',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}
