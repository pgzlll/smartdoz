import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/reminder.dart';

class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance =
      LocalNotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // ŞİMDİLİK BURAYI YORUMA ALDIK (Bildirimlerin sessizce çökmesini engellemek için)
    // await _plugin
    //     .resolvePlatformSpecificImplementation
    //         <AndroidFlutterLocalNotificationsPlugin>()
    //     ?.requestNotificationsPermission();

    _initialized = true;
  }

  // ── Schedule ───────────────────────────────────────────────────────────────

  Future<void> scheduleReminder(Reminder reminder) async {
    final scheduledDate = tz.TZDateTime.from(reminder.plannedAt, tz.local);
    
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      _notificationId(reminder.id),
      '💊 İlaç Zamanı',
      '${reminder.medicationName} — ${reminder.dosage}',
      scheduledDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'medication_reminders',
          'İlaç Hatırlatıcıları',
          channelDescription: 'SmartDoz ilaç hatırlatma bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
          actions: const [
            AndroidNotificationAction(
              'action_taken',
              'Aldım ✓',
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              'action_snooze',
              'Ertele',
              showsUserInterface: true,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          categoryIdentifier: 'medication_reminder',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: reminder.id,
    );
  }

  Future<void> cancelReminder(String reminderId) async {
    await _plugin.cancel(_notificationId(reminderId));
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> scheduleAll(List<Reminder> reminders) async {
    for (final reminder in reminders) {
      if (reminder.status == ReminderStatus.pending) {
        await scheduleReminder(reminder);
      }
    }
  }

  void _onNotificationTap(NotificationResponse response) {
    // payload = reminderId — Phase 6'da FCM action handler ile genişletilecek
    // ignore: avoid_print
    print('Bildirime tıklandı: ${response.payload}');
  }

  int _notificationId(String reminderId) =>
      reminderId.hashCode.abs() % 2147483647;


}