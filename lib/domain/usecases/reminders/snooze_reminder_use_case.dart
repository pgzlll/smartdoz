import '../../repositories/reminder_repository.dart';

class SnoozeReminderUseCase {
  SnoozeReminderUseCase(this._repository);
  final ReminderRepository _repository;

  /// [snoozeMinutes] dakika sonraya erteler. Varsayılan: 10 dakika.
  Future<void> call({
    required String reminderId,
    int snoozeMinutes = 10,
  }) {
    final snoozedUntil = DateTime.now().add(Duration(minutes: snoozeMinutes));
    return _repository.markSnoozed(
      reminderId: reminderId,
      snoozedUntil: snoozedUntil,
    );
  }
}