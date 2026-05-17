import '../entities/reminder.dart';
import '../entities/user.dart';

/// Phase 6: Grace sonrası MISSED kontrolü planlama (platform implementasyonu).
abstract interface class MissedCheckPort {
  Future<void> ensureInitialized();

  Future<void> scheduleForReminder(
    Reminder reminder,
    NotificationPrefs prefs,
  );

  Future<void> scheduleAll(
    List<Reminder> reminders,
    NotificationPrefs prefs,
  );

  Future<void> cancelForReminder(String reminderId);
}
