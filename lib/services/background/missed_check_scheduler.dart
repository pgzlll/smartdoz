import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../../domain/entities/reminder.dart';
import '../../domain/entities/user.dart';
import '../../domain/ports/missed_check_port.dart';
import 'missed_reminder_task.dart';

/// Reminder oluşturulduğunda / ertelendiğinde grace sonrası MISSED kontrolü planlar.
class MissedCheckScheduler implements MissedCheckPort {
  MissedCheckScheduler();

  /// WorkManager yalnızca Android'de güvenilir; iOS'ta reconcile (app resume) kullanılır.
  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> ensureInitialized() async {
    // Workmanager main() içinde bir kez initialize edilir (0.9+ gereksinimi).
  }

  @override
  Future<void> scheduleForReminder(
    Reminder reminder,
    NotificationPrefs prefs,
  ) async {
    if (!_supported || !prefs.missedCheckEnabled) return;

    final doseTime = reminder.status == ReminderStatus.snoozed &&
            reminder.snoozedUntil != null
        ? reminder.snoozedUntil!
        : reminder.plannedAt;

    final runAt = doseTime.add(Duration(minutes: prefs.missedGraceMinutes));
    if (runAt.isBefore(DateTime.now())) return;

    final uniqueName = '$missedCheckUniquePrefix${reminder.id}';
    await Workmanager().registerOneOffTask(
      uniqueName,
      missedCheckTaskName,
      inputData: {'reminderId': reminder.id},
      initialDelay: runAt.difference(DateTime.now()),
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
      tag: reminder.id,
    );
  }

  @override
  Future<void> scheduleAll(
    List<Reminder> reminders,
    NotificationPrefs prefs,
  ) async {
    for (final r in reminders) {
      if (r.status == ReminderStatus.pending ||
          r.status == ReminderStatus.notified) {
        await scheduleForReminder(r, prefs);
      }
    }
  }

  @override
  Future<void> cancelForReminder(String reminderId) async {
    if (!_supported) return;
    await Workmanager().cancelByUniqueName(
      '$missedCheckUniquePrefix$reminderId',
    );
  }
}
