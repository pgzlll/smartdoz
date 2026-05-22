import '../entities/reminder.dart';

/// Phase 9: Onaylanmış sesli okuma (`appliedVoiceReadout`) tüketim kuralları.
abstract final class VoiceReadoutPolicy {
  static const Duration proactiveWindow = Duration(hours: 1);
  static const double readoutSpeechRate = 0.42;
  static const double defaultSpeechRate = 0.5;

  /// Sesli okuma etkin ilaçların hatırlatıcılarını öne alır.
  static List<Reminder> prioritizeReminders({
    required List<Reminder> reminders,
    required Set<String> voiceReadoutMedIds,
    required DateTime Function(Reminder) effectiveDue,
  }) {
    final copy = List<Reminder>.from(reminders);
    copy.sort((a, b) {
      final aPriority = voiceReadoutMedIds.contains(a.medId);
      final bPriority = voiceReadoutMedIds.contains(b.medId);
      if (aPriority != bPriority) return aPriority ? -1 : 1;
      return effectiveDue(a).compareTo(effectiveDue(b));
    });
    return copy;
  }

  /// Yaklaşan veya gecikmiş, sesli okuma etkin bekleyen dozlar.
  static List<Reminder> dueForProactiveReadout({
    required List<Reminder> reminders,
    required Set<String> voiceReadoutMedIds,
    required DateTime Function(Reminder) effectiveDue,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final horizon = clock.add(proactiveWindow);

    return reminders.where((r) {
      if (!voiceReadoutMedIds.contains(r.medId)) return false;
      if (r.status != ReminderStatus.pending &&
          r.status != ReminderStatus.notified) {
        return false;
      }
      final due = effectiveDue(r);
      return !due.isAfter(horizon);
    }).toList()
      ..sort((a, b) => effectiveDue(a).compareTo(effectiveDue(b)));
  }

  static bool isVoiceReadoutEnabled(
    String medId,
    Set<String> voiceReadoutMedIds,
  ) =>
      voiceReadoutMedIds.contains(medId);
}
