import '../../entities/conflict_result.dart';
import '../../entities/reminder.dart';

/// Verilen hatırlatıcı listesinde O(n log n) line-sweep ile
/// zaman çakışması tespiti yapar.
/// Tamamen client-side — Firebase veya AI çağrısı yok.
class DetectConflictsUseCase {
  const DetectConflictsUseCase();

  static const int _thresholdMinutes = 15;

  /// [reminders] listesindeki ilaçlar arasında [_thresholdMinutes] dakika
  /// içinde kalan çakışmaları döner.
  List<ConflictResult> call(List<Reminder> reminders) {
    if (reminders.length < 2) return [];

    // O(n log n) sıralama
    final sorted = [...reminders]
      ..sort((a, b) => a.plannedAt.compareTo(b.plannedAt));

    final conflicts = <ConflictResult>[];

    // Kayan pencere (sliding window) ile O(n) tarama
    int left = 0;
    for (int right = 1; right < sorted.length; right++) {
      // Sol sınırı eşiğin dışına çık
      while (sorted[right]
              .plannedAt
              .difference(sorted[left].plannedAt)
              .inMinutes >
          _thresholdMinutes) {
        left++;
      }
      // Penceredeki tüm çiftleri karşılaştır
      for (int k = left; k < right; k++) {
        if (sorted[k].medId == sorted[right].medId) continue;
        final diff = sorted[right]
            .plannedAt
            .difference(sorted[k].plannedAt)
            .inMinutes;
        conflicts.add(ConflictResult(
          reminderA: sorted[k],
          reminderB: sorted[right],
          timeDiffMinutes: diff,
        ));
      }
    }

    return conflicts;
  }
}
