import '../../repositories/reminder_repository.dart';

class AcknowledgeReminderUseCase {
  AcknowledgeReminderUseCase(this._repository);
  final ReminderRepository _repository;

  Future<void> call(String reminderId) =>
      _repository.markAcked(reminderId);
}