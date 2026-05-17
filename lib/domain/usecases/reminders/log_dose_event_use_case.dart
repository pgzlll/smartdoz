import '../../entities/dose_event.dart';
import '../../repositories/dose_event_repository.dart';
import '../../repositories/reminder_repository.dart';

class LogDoseEventUseCase {
  LogDoseEventUseCase({
    required DoseEventRepository doseEventRepository,
    required ReminderRepository reminderRepository,
  })  : _doseEventRepository = doseEventRepository,
        _reminderRepository = reminderRepository;

  final DoseEventRepository _doseEventRepository;
  final ReminderRepository _reminderRepository;

  Future<void> call({
    required String reminderId,
    required String medId,
    required DoseEventAction action,
  }) async {
    final reminder = await _reminderRepository.getReminder(reminderId);
    if (reminder == null) return;

    final now = DateTime.now();
    final requestId =
        '${reminderId}_${action.name}_${now.microsecondsSinceEpoch}';

    final event = DoseEvent(
      id: '',
      uid: reminder.uid,
      medId: medId,
      reminderId: reminderId,
      action: action,
      eventAt: now,
      clientRequestId: requestId,
    );

    await _doseEventRepository.appendEvent(event);
  }
}
