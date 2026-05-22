/// Kişiselleştirme parametreleri — öneriler kullanıcı onayı olmadan uygulanmaz (Kural 5).
class PersonalizationParams {
  const PersonalizationParams({
    required this.uid,
    this.suggestedTimeShifts = const {},
    this.secondaryReminderSuggestions = const {},
    this.voiceReadoutSuggestions = const {},
    this.appliedTimeShifts = const {},
    this.appliedSecondaryReminders = const {},
    this.appliedVoiceReadout = const {},
    this.dismissedSuggestions = const {},
    this.escalationSettings = const EscalationSettings(),
    this.lastEvaluatedAt,
    required this.lastUpdated,
  });

  final String uid;
  final Map<String, int> suggestedTimeShifts;
  final Map<String, bool> secondaryReminderSuggestions;
  final Map<String, bool> voiceReadoutSuggestions;
  final Map<String, int> appliedTimeShifts;
  final Map<String, bool> appliedSecondaryReminders;
  final Map<String, bool> appliedVoiceReadout;

  /// medId → reddedilen öneri anahtarları (örn. `time_shift`, `secondary_reminder`).
  final Map<String, List<String>> dismissedSuggestions;
  final EscalationSettings escalationSettings;
  final DateTime? lastEvaluatedAt;
  final DateTime lastUpdated;

  bool hasPendingSuggestions(String medId) {
    if (isDismissed(medId, PersonalizationSuggestionKind.timeShift) &&
        isDismissed(medId, PersonalizationSuggestionKind.secondaryReminder) &&
        isDismissed(medId, PersonalizationSuggestionKind.voiceReadout)) {
      return false;
    }
    if (!isDismissed(medId, PersonalizationSuggestionKind.timeShift) &&
        suggestedTimeShifts.containsKey(medId) &&
        !appliedTimeShifts.containsKey(medId)) {
      return true;
    }
    if (!isDismissed(medId, PersonalizationSuggestionKind.secondaryReminder) &&
        secondaryReminderSuggestions[medId] == true &&
        appliedSecondaryReminders[medId] != true) {
      return true;
    }
    if (!isDismissed(medId, PersonalizationSuggestionKind.voiceReadout) &&
        voiceReadoutSuggestions[medId] == true &&
        appliedVoiceReadout[medId] != true) {
      return true;
    }
    return false;
  }

  Iterable<String> get medicationsWithPendingSuggestions sync* {
    final ids = <String>{
      ...suggestedTimeShifts.keys,
      ...secondaryReminderSuggestions.keys,
      ...voiceReadoutSuggestions.keys,
    };
    for (final medId in ids) {
      if (hasPendingSuggestions(medId)) yield medId;
    }
  }

  bool isDismissed(String medId, PersonalizationSuggestionKind kind) {
    return dismissedSuggestions[medId]?.contains(kind.storageKey) ?? false;
  }

  /// Phase 9 onayı sonrası — Module 5 (sesli asistan) bu ilacı önceliklendirir.
  bool hasVoiceReadoutFor(String medId) => appliedVoiceReadout[medId] == true;

  Set<String> get voiceReadoutMedIds => appliedVoiceReadout.entries
      .where((e) => e.value)
      .map((e) => e.key)
      .toSet();
}

enum PersonalizationSuggestionKind {
  timeShift('time_shift'),
  secondaryReminder('secondary_reminder'),
  voiceReadout('voice_readout');

  const PersonalizationSuggestionKind(this.storageKey);
  final String storageKey;
}

class EscalationSettings {
  const EscalationSettings({
    this.enabled = true,
    this.consecutiveMissedThreshold = 3,
    this.lowAdherenceThreshold = 0.5,
    this.caregiverRef,
  });

  final bool enabled;
  final int consecutiveMissedThreshold;
  final double lowAdherenceThreshold;
  final String? caregiverRef;
}
