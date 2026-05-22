import '../../entities/personalization_params.dart';
import '../../repositories/analytics_repository.dart';
import '../../repositories/personalization_repository.dart';
import '../../services/personalization_engine.dart';

/// Davranış kalıplarını okur, önerileri `personalizationParams` içine yazar.
/// Hiçbir öneriyi otomatik uygulamaz (Kural 5).
class EvaluatePersonalizationSuggestionsUseCase {
  EvaluatePersonalizationSuggestionsUseCase({
    required PersonalizationRepository personalizationRepository,
    required AnalyticsRepository analyticsRepository,
    PersonalizationEngine engine = const PersonalizationEngine(),
    this.evaluationWindowDays = 14,
    this.minHoursBetweenEvaluations = 6,
  })  : _personalization = personalizationRepository,
        _analytics = analyticsRepository,
        _engine = engine;

  final PersonalizationRepository _personalization;
  final AnalyticsRepository _analytics;
  final PersonalizationEngine _engine;
  final int evaluationWindowDays;
  final int minHoursBetweenEvaluations;

  Future<PersonalizationParams?> call({required String uid}) async {
    final existing = await _personalization.getParams(uid);
    if (existing?.lastEvaluatedAt != null) {
      final elapsed = DateTime.now().difference(existing!.lastEvaluatedAt!);
      if (elapsed.inHours < minHoursBetweenEvaluations) {
        return existing;
      }
    }

    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: evaluationWindowDays - 1));

    final metrics = await _analytics.getAdherenceMetrics(
      uid: uid,
      from: from,
      to: now,
    );
    final perMed = await _personalization.getMedicationBehaviorStats(
      uid: uid,
      from: from,
      to: now,
    );

    final evaluation = _engine.evaluate(
      uid: uid,
      overallMetrics: metrics,
      perMedStats: perMed,
      existing: existing,
    );

    final cleaned = PersonalizationParams(
      uid: uid,
      suggestedTimeShifts: evaluation.suggestedTimeShifts,
      secondaryReminderSuggestions: evaluation.secondaryReminderSuggestions,
      voiceReadoutSuggestions: evaluation.voiceReadoutSuggestions,
      appliedTimeShifts: existing?.appliedTimeShifts ?? const {},
      appliedSecondaryReminders: existing?.appliedSecondaryReminders ?? const {},
      appliedVoiceReadout: existing?.appliedVoiceReadout ?? const {},
      dismissedSuggestions: existing?.dismissedSuggestions ?? const {},
      escalationSettings: evaluation.escalationSettings,
      lastEvaluatedAt: now,
      lastUpdated: now,
    );

    await _personalization.upsertSuggestions(params: cleaned);
    return cleaned;
  }
}
