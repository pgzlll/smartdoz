import '../../entities/reminder.dart';
import '../../repositories/reminder_repository.dart';

class GetRemindersForDayUseCase {
  GetRemindersForDayUseCase(this._repository);
  final ReminderRepository _repository;

  Stream<List<Reminder>> call({required String uid, required DateTime day}) {
    final from = DateTime(day.year, day.month, day.day);
    final to = from.add(const Duration(days: 1));
    return _repository.watchRemindersForRange(uid: uid, from: from, to: to);
  }
}