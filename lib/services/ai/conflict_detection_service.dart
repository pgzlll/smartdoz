import '../../domain/entities/conflict_result.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/usecases/interactions/detect_conflicts_use_case.dart';

/// Hatırlatıcılar arasındaki zaman çakışmalarını tespit eden singleton servis.
/// O(n log n) line-sweep algoritması kullanır.
/// Tamamen client-side — ağ veya Firebase bağlantısı gerektirmez.
class ConflictDetectionService {
  ConflictDetectionService._();

  static final ConflictDetectionService instance =
      ConflictDetectionService._();

  final _useCase = const DetectConflictsUseCase();

  static const int thresholdMinutes = 15;

  /// Verilen hatırlatıcı listesinde çakışmaları tespit eder.
  List<ConflictResult> detect(List<Reminder> reminders) =>
      _useCase(reminders);

  /// Bugünkü hatırlatıcılar için çakışma var mı?
  bool hasConflicts(List<Reminder> reminders) =>
      _useCase(reminders).isNotEmpty;

  /// Belirli bir hatırlatıcıyla çakışan diğer hatırlatıcıları döner.
  List<ConflictResult> conflictsFor(
      Reminder reminder, List<Reminder> allReminders) {
    return _useCase(allReminders)
        .where((c) =>
            c.reminderA.id == reminder.id || c.reminderB.id == reminder.id)
        .toList();
  }
}
