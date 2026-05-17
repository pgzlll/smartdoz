import '../../ports/missed_check_port.dart';
import '../../repositories/reminder_repository.dart';

class AcknowledgeReminderUseCase {
  AcknowledgeReminderUseCase(
    this._repository,
    this._missedCheck,
  );

  final ReminderRepository _repository;
  final MissedCheckPort _missedCheck;

  Future<void> call(String reminderId) async {
    await _repository.markAcked(reminderId);
    await _missedCheck.cancelForReminder(reminderId);
  }
}