import '../entities/reminder.dart';

abstract interface class ReminderRepository {
  /// Belirli gün aralığındaki reminderleri dinler.
  Stream<List<Reminder>> watchRemindersForRange({
    required String uid,
    required DateTime from,
    required DateTime to,
  });

  /// Tek reminder getirir.
  Future<Reminder?> getReminder(String reminderId);

  /// Reminder batch oluşturur (rolling-window).
  Future<void> createReminders(List<Reminder> reminders);

  /// FSM state geçişi — NOTIFIED
  Future<void> markNotified(String reminderId);

  /// FSM state geçişi — ACKED (ilaç alındı)
  Future<void> markAcked(String reminderId);

  /// FSM state geçişi — SNOOZED
  Future<void> markSnoozed({
    required String reminderId,
    required DateTime snoozedUntil,
  });

  /// FSM state geçişi — MISSED (Cloud Function yapar ama client da tetikleyebilir)
  Future<void> markMissed(String reminderId);
}

sealed class ReminderFailure implements Exception {
  const ReminderFailure(this.message);
  final String message;
}

final class ReminderNotFoundFailure extends ReminderFailure {
  const ReminderNotFoundFailure() : super('Hatırlatıcı bulunamadı.');
}

final class UnknownReminderFailure extends ReminderFailure {
  const UnknownReminderFailure(super.message);
}