import '../../entities/escalation_event.dart';
import '../../entities/personalization_params.dart';
import '../../entities/user.dart';
import '../../repositories/analytics_repository.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/escalation_repository.dart';
import '../../repositories/personalization_repository.dart';

/// Phase 9 desen tabanlı bakıcı uyarıları — Phase 6 MISSED pipeline'ını tekrarlamaz.
class EvaluatePatternEscalationsUseCase {
  EvaluatePatternEscalationsUseCase({
    required PersonalizationRepository personalizationRepository,
    required AnalyticsRepository analyticsRepository,
    required EscalationRepository escalationRepository,
    required AuthRepository authRepository,
    this.evaluationWindowDays = 14,
  })  : _personalization = personalizationRepository,
        _analytics = analyticsRepository,
        _escalation = escalationRepository,
        _auth = authRepository;

  final PersonalizationRepository _personalization;
  final AnalyticsRepository _analytics;
  final EscalationRepository _escalation;
  final AuthRepository _auth;
  final int evaluationWindowDays;

  Future<void> call() async {
    final user = await _auth.getCurrentUser();
    if (user == null) return;
    if (!_shouldNotifyCaregiver(user)) return;

    final params = await _personalization.getParams(user.uid);
    final settings = params?.escalationSettings ?? const EscalationSettings();
    if (!settings.enabled) return;

    final caregiverUid = user.caregiverContact!.linkedCaregiverUid!;
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: evaluationWindowDays - 1));

    final metrics = await _analytics.getAdherenceMetrics(
      uid: user.uid,
      from: from,
      to: now,
    );

    if (metrics.plannedCount >= 8 &&
        metrics.adherenceRate < settings.lowAdherenceThreshold) {
      final exists = await _escalation.hasRecentEscalationForReason(
        patientUid: user.uid,
        reason: EscalationReason.lowAdherence,
        within: const Duration(hours: 24),
      );
      if (!exists) {
        await _escalation.createPatternEscalation(
          patientUid: user.uid,
          caregiverUid: caregiverUid,
          reason: EscalationReason.lowAdherence,
          adherenceRate: metrics.adherenceRate,
        );
      }
    }

    final trailingMissed = await _personalization.countTrailingMissedReminders(
      uid: user.uid,
    );
    if (trailingMissed >= settings.consecutiveMissedThreshold) {
      final exists = await _escalation.hasRecentEscalationForReason(
        patientUid: user.uid,
        reason: EscalationReason.consecutiveMissed,
        within: const Duration(hours: 24),
      );
      if (!exists) {
        await _escalation.createPatternEscalation(
          patientUid: user.uid,
          caregiverUid: caregiverUid,
          reason: EscalationReason.consecutiveMissed,
          consecutiveMissed: trailingMissed,
        );
      }
    }

    if (metrics.plannedCount >= 6 &&
        metrics.takenCount == 0 &&
        metrics.missedCount >= 3) {
      final exists = await _escalation.hasRecentEscalationForReason(
        patientUid: user.uid,
        reason: EscalationReason.extendedInactivity,
        within: const Duration(hours: 48),
      );
      if (!exists) {
        await _escalation.createPatternEscalation(
          patientUid: user.uid,
          caregiverUid: caregiverUid,
          reason: EscalationReason.extendedInactivity,
        );
      }
    }
  }

  bool _shouldNotifyCaregiver(AppUser user) {
    final prefs = user.notificationPrefs;
    final contact = user.caregiverContact;
    if (!prefs.notifyCaregiverOnMissed) return false;
    if (contact == null) return false;
    if (!contact.consentGiven) return false;
    final uid = contact.linkedCaregiverUid;
    return uid != null && uid.isNotEmpty;
  }
}
