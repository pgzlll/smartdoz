import '../entities/adherence_metrics.dart';
import '../entities/medication_behavior_stats.dart';
import '../entities/personalization_params.dart';

/// Phase 9 istemci tarafı kural motoru — öneri üretir, asla otomatik uygulamaz.
class PersonalizationEngine {
  const PersonalizationEngine();

  static const int maxTimeShiftMinutes = 30;
  static const int defaultTimeShiftMinutes = 15;
  static const int secondaryReminderLeadMinutes = 15;

  static const double highMissRateThreshold = 0.35;
  static const double highSnoozeRateThreshold = 1.5;
  static const double lateAckRateThreshold = 0.4;
  static const int minRemindersForMedPattern = 4;

  PersonalizationEvaluation evaluate({
    required String uid,
    required AdherenceMetrics overallMetrics,
    required List<MedicationBehaviorStats> perMedStats,
    PersonalizationParams? existing,
  }) {
    final timeShifts = <String, int>{};
    final secondary = <String, bool>{};
    final voice = <String, bool>{};

    for (final stats in perMedStats) {
      if (stats.plannedCount < minRemindersForMedPattern) continue;

      final medId = stats.medId;
      if (existing?.appliedTimeShifts.containsKey(medId) ?? false) continue;
      if (existing?.isDismissed(medId, PersonalizationSuggestionKind.timeShift) ??
          false) {
        // skip time shift suggestion
      } else if (stats.avgSnoozePerReminder >= highSnoozeRateThreshold ||
          stats.lateAckRate >= lateAckRateThreshold) {
        final shift = stats.avgSnoozePerReminder >= highSnoozeRateThreshold
            ? defaultTimeShiftMinutes
            : (defaultTimeShiftMinutes ~/ 2);
        timeShifts[medId] = shift.clamp(-maxTimeShiftMinutes, maxTimeShiftMinutes);
      }

      if (!(existing?.appliedSecondaryReminders[medId] ?? false) &&
          !(existing?.isDismissed(
                medId,
                PersonalizationSuggestionKind.secondaryReminder,
              ) ??
              false) &&
          stats.missRate >= highMissRateThreshold) {
        secondary[medId] = true;
      }

      if (!(existing?.appliedVoiceReadout[medId] ?? false) &&
          !(existing?.isDismissed(
                medId,
                PersonalizationSuggestionKind.voiceReadout,
              ) ??
              false) &&
          (stats.missRate >= highMissRateThreshold ||
              stats.avgSnoozePerReminder >= highSnoozeRateThreshold)) {
        voice[medId] = true;
      }
    }

    final settings = existing?.escalationSettings ?? const EscalationSettings();
    final shouldEscalateLowAdherence = settings.enabled &&
        overallMetrics.plannedCount >= 8 &&
        overallMetrics.adherenceRate < settings.lowAdherenceThreshold;

    final consecutiveMissed = _countTrailingMissed(perMedStats);
    final shouldEscalateConsecutive = settings.enabled &&
        consecutiveMissed >= settings.consecutiveMissedThreshold;

    final shouldEscalateInactivity = settings.enabled &&
        overallMetrics.plannedCount >= 6 &&
        overallMetrics.takenCount == 0 &&
        overallMetrics.missedCount >= 3;

    return PersonalizationEvaluation(
      uid: uid,
      suggestedTimeShifts: timeShifts,
      secondaryReminderSuggestions: secondary,
      voiceReadoutSuggestions: voice,
      escalationSettings: settings,
      shouldEscalateLowAdherence: shouldEscalateLowAdherence,
      shouldEscalateConsecutiveMissed: shouldEscalateConsecutive,
      consecutiveMissedCount: consecutiveMissed,
      adherenceRateForEscalation: overallMetrics.adherenceRate,
      shouldEscalateExtendedInactivity: shouldEscalateInactivity,
    );
  }

  int _countTrailingMissed(List<MedicationBehaviorStats> stats) {
    return stats.fold<int>(0, (sum, s) => sum + s.missedCount);
  }
}

class PersonalizationEvaluation {
  const PersonalizationEvaluation({
    required this.uid,
    required this.suggestedTimeShifts,
    required this.secondaryReminderSuggestions,
    required this.voiceReadoutSuggestions,
    required this.escalationSettings,
    required this.shouldEscalateLowAdherence,
    required this.shouldEscalateConsecutiveMissed,
    required this.consecutiveMissedCount,
    required this.adherenceRateForEscalation,
    required this.shouldEscalateExtendedInactivity,
  });

  final String uid;
  final Map<String, int> suggestedTimeShifts;
  final Map<String, bool> secondaryReminderSuggestions;
  final Map<String, bool> voiceReadoutSuggestions;
  final EscalationSettings escalationSettings;
  final bool shouldEscalateLowAdherence;
  final bool shouldEscalateConsecutiveMissed;
  final int consecutiveMissedCount;
  final double adherenceRateForEscalation;
  final bool shouldEscalateExtendedInactivity;
}
