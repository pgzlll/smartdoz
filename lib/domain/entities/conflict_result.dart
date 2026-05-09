import 'reminder.dart';

/// İki hatırlatıcı arasında tespit edilen zaman çakışmasını temsil eder.
/// Saf Dart sınıfı — Firebase veya Flutter bağımlılığı yok.
class ConflictResult {
  const ConflictResult({
    required this.reminderA,
    required this.reminderB,
    required this.timeDiffMinutes,
  });

  final Reminder reminderA;
  final Reminder reminderB;
  final int timeDiffMinutes;

  String get medIdA => reminderA.medId;
  String get medIdB => reminderB.medId;
  String get medNameA => reminderA.medicationName;
  String get medNameB => reminderB.medicationName;

  @override
  String toString() =>
      'ConflictResult($medNameA ↔ $medNameB, fark: ${timeDiffMinutes}dk)';
}
