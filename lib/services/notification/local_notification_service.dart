import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_init;

import '../../app/di.dart';
import '../../app/firebase_bootstrap.dart';
import '../../domain/entities/escalation_event.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/usecases/reminders/acknowledge_reminder_use_case.dart';
import '../../domain/usecases/reminders/snooze_reminder_use_case.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/usecases/stock/decrement_stock_use_case.dart';
import 'notification_scheduler.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  final payload = response.payload;
  if (payload == null) return;

  WidgetsFlutterBinding.ensureInitialized();
  
  await ensureFirebaseInitialized();
  
  if (!sl.isRegistered<ReminderRepository>()) {
    await setupDependencies();
    tz_init.initializeTimeZones();
  }

  // Firebase Auth'un diskten kullanıcı oturumunu yüklemesini bekle (Cold Start için)
  if (FirebaseAuth.instance.currentUser == null) {
    try {
      await FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null).timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  if (response.actionId == 'action_taken') {
    try {
      final ack = sl<AcknowledgeReminderUseCase>();
      await ack(payload);
      await LocalNotificationService.instance.cancelReminder(payload);

      // Stok düşümü — medId'yi reminder'dan oku
      final repo = sl<ReminderRepository>();
      final reminder = await repo.getReminder(payload);
      if (reminder != null && reminder.medId.isNotEmpty) {
        final decrement = sl<DecrementStockUseCase>();
        await decrement(reminder.medId);
      }
    } catch (_) {}
  } else if (response.actionId == 'action_snooze') {
    try {
      final snooze = sl<SnoozeReminderUseCase>();
      await snooze(reminderId: payload, snoozeMinutes: 10);
      await LocalNotificationService.instance.cancelReminder(payload);

      final repo = sl<ReminderRepository>();
      final reminder = await repo.getReminder(payload);
      if (reminder != null && reminder.snoozedUntil != null) {
        await sl<NotificationScheduler>().rescheduleAfterSnooze(
          reminder: reminder,
          snoozedUntil: reminder.snoozedUntil!,
        );
      }
    } catch (_) {}
  }
}

class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance =
      LocalNotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// StockNotificationService gibi dış servisler için plugin erişimi
  FlutterLocalNotificationsPlugin get plugin => _plugin;

  // ── Init ───────────────────────────────────────────────────────────────────

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      // iOS bildirim kategorisi — 'Aldım' ve 'Ertele' butonları için zorunlu
      notificationCategories: [
        DarwinNotificationCategory(
          'medication_reminder',
          actions: [
            DarwinNotificationAction.plain(
              'action_taken',
              'Aldım ✓',
              // foreground: false → uygulamayı ön plana taşımaz
              options: <DarwinNotificationActionOption>{},
            ),
            DarwinNotificationAction.plain(
              'action_snooze',
              'Ertele',
              options: <DarwinNotificationActionOption>{},
            ),
          ],
          options: <DarwinNotificationCategoryOption>{},
        ),
      ],
    );

    await _plugin.initialize(
      InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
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
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime.from(reminder.plannedAt, tz.local);

    if (scheduledDate.isBefore(now)) {
      final lateBy = now.difference(scheduledDate);
      if (lateBy <= const Duration(minutes: 2)) {
        scheduledDate = now.add(const Duration(seconds: 8));
      } else {
        return;
      }
    }

    await _plugin.zonedSchedule(
      _notificationId(reminder.id),
      '💊 İlaç Zamanı',
      '${reminder.medicationName} — ${reminder.dosage}',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medication_reminders',
          'İlaç Hatırlatıcıları',
          channelDescription: 'SmartDoz ilaç hatırlatma bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
          actions: [
            AndroidNotificationAction(
              'action_taken',
              'Aldım ✓',
              showsUserInterface: false,
            ),
            AndroidNotificationAction(
              'action_snooze',
              'Ertele',
              showsUserInterface: false,
            ),
          ],
        ),
        iOS: DarwinNotificationDetails(
          categoryIdentifier: 'medication_reminder',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.alarmClock,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: reminder.id,
    );
  }

  Future<void> cancelReminder(String reminderId) async {
    await _plugin.cancel(_notificationId(reminderId));
    await _plugin.cancel(_secondaryNotificationId(reminderId));
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> scheduleAll(
    List<Reminder> reminders, {
    bool secondaryReminderEnabled = false,
    int secondaryLeadMinutes = 15,
  }) async {
    for (final reminder in reminders) {
      if (reminder.status == ReminderStatus.pending) {
        await scheduleReminder(reminder);
        if (secondaryReminderEnabled) {
          await scheduleSecondaryPreReminder(
            reminder: reminder,
            leadMinutes: secondaryLeadMinutes,
          );
        }
      } else if (reminder.status == ReminderStatus.snoozed &&
          reminder.snoozedUntil != null) {
        final rescheduled = reminder.copyWith(plannedAt: reminder.snoozedUntil!);
        await scheduleReminder(rescheduled);
      }
    }
  }

  /// Ana hatırlatıcıdan [leadMinutes] önce ikincil uyarı (davranışsal, ilaç adı yok).
  Future<void> scheduleSecondaryPreReminder({
    required Reminder reminder,
    int leadMinutes = 15,
  }) async {
    final preTime = reminder.plannedAt.subtract(Duration(minutes: leadMinutes));
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime.from(preTime, tz.local);
    if (scheduledDate.isBefore(now)) return;

    await _plugin.zonedSchedule(
      _secondaryNotificationId(reminder.id),
      'Yaklaşan Doz',
      'Planlanan doz zamanınıza yaklaşıyorsunuz.',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medication_pre_reminders',
          'Ön Hatırlatıcılar',
          channelDescription: 'Ana hatırlatıcıdan önce davranışsal uyarı',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'secondary:${reminder.id}',
    );
  }

  void _onNotificationTap(NotificationResponse response) async {
    final payload = response.payload;
    if (payload == null) return;
    
    if (response.actionId == 'action_taken') {
      try {
        final ack = sl<AcknowledgeReminderUseCase>();
        await ack(payload);
        await cancelReminder(payload);
      } catch (_) {}
    } else if (response.actionId == 'action_snooze') {
      try {
        final snooze = sl<SnoozeReminderUseCase>();
        await snooze(reminderId: payload, snoozeMinutes: 10);
        await cancelReminder(payload);

        final repo = sl<ReminderRepository>();
        final reminder = await repo.getReminder(payload);
        if (reminder != null && reminder.snoozedUntil != null) {
          await sl<NotificationScheduler>().rescheduleAfterSnooze(
            reminder: reminder,
            snoozedUntil: reminder.snoozedUntil!,
          );
        }
      } catch (_) {}
    }
  }

  int _notificationId(String reminderId) =>
      reminderId.hashCode.abs() % 2147483647;

  int _secondaryNotificationId(String reminderId) =>
      ('secondary_$reminderId').hashCode.abs() % 2147483647;

  // ── Phase 6: Bakıcı davranışsal bildirimi (ilaç adı/doz yok) ───────────────

  Future<void> showCaregiverEscalation({
    required String eventId,
    required DateTime triggeredAt,
    EscalationReason reason = EscalationReason.missedDose,
  }) async {
    final id = eventId.hashCode.abs() % 2147483647;
    final body = switch (reason) {
      EscalationReason.missedDose =>
        'Bağlı kullanıcının planlanan doz alımında düzensizlik tespit edildi. '
            'Lütfen kullanıcıyla iletişime geçin.',
      EscalationReason.consecutiveMissed =>
        'Bağlı kullanıcıda art arda doz kaçırma davranışı gözlemlendi. '
            'Lütfen kullanıcıyla iletişime geçin.',
      EscalationReason.lowAdherence =>
        'Bağlı kullanıcının ilaç alım uyumunda düşüş gözlemlendi. '
            'Lütfen kullanıcıyla iletişime geçin.',
      EscalationReason.extendedInactivity =>
        'Bağlı kullanıcıda uzun süreli ilaç alım hareketsizliği gözlemlendi. '
            'Lütfen kullanıcıyla iletişime geçin.',
    };
    await _plugin.show(
      id,
      'SmartDoz — Bakıcı Bildirimi',
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'caregiver_escalations',
          'Bakıcı Uyarıları',
          channelDescription:
              'Davranışsal uyum bildirimleri — klinik içerik içermez',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: 'caregiver_escalation:$eventId',
    );
  }

  Future<void> showPatientMissedDose({required String reminderId}) async {
    final id = ('missed_$reminderId').hashCode.abs() % 2147483647;
    await _plugin.show(
      id,
      'Doz Kaçırıldı',
      'Planlanan doz süresi doldu ve alım kaydedilmedi.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'missed_doses',
          'Kaçırılan Dozlar',
          channelDescription: 'Grace süresi sonrası kaçırılan doz bildirimleri',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: reminderId,
    );
  }
}