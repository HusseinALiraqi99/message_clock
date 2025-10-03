// lib/services/notification_service.dart
import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// استدعِ هذه الدالة مرة واحدة عند بداية التطبيق (داخل main)
  static Future<void> init() async {
    // تهيئة مكتبة timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.local);

    // إعدادات اندرويد الابتدائية
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidInit);

    await _notificationsPlugin.initialize(initSettings);
  }

  /// اطلب صلاحية الإشعارات على Android 13+
  static Future<bool?> requestPermissions() async {
    if (!Platform.isAndroid) return null;
    final androidImpl = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    return await androidImpl?.requestNotificationsPermission();
  }

  /// جدولة إشعار (إشعار لمرة واحدة أو متكرر حسب matchDateTimeComponents)
static Future<void> scheduleNotification({
  required int id,
  required String title,
  required String body,
  required DateTime dateTime,
}) async {
  final tz.TZDateTime scheduled = tz.TZDateTime.from(dateTime, tz.local);

  final androidDetails = AndroidNotificationDetails(
    'reminder_channel',
    'التذكيرات',
    channelDescription: 'قناة إشعارات التذكير',
    importance: Importance.max,
    priority: Priority.high,
  );

  final notificationDetails = NotificationDetails(android: androidDetails);

  await _notificationsPlugin.zonedSchedule(
    id,
    title,
    body,
    scheduled,
    notificationDetails,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    payload: body,
  );
}


  /// إلغاء إشعار محدد
  static Future<void> cancelNotification(int id) async =>
      await _notificationsPlugin.cancel(id);

  /// إلغاء جميع الإشعارات
  static Future<void> cancelAllNotifications() async =>
      await _notificationsPlugin.cancelAll();
}
