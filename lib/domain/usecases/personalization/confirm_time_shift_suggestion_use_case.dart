import '../../entities/medication.dart';
import '../../repositories/medication_repository.dart';
import '../../repositories/personalization_repository.dart';
import '../../services/personalization_engine.dart';
import '../../../utils/personalization/time_shift_utils.dart';
import '../../../services/notification/notification_scheduler.dart';

/// Zaman kaydırma önerisini kullanıcı onayıyla uygular.
class ConfirmTimeShiftSuggestionUseCase {
  ConfirmTimeShiftSuggestionUseCase({
    required PersonalizationRepository personalizationRepository,
    required MedicationRepository medicationRepository,
    required NotificationScheduler notificationScheduler,
  })  : _personalization = personalizationRepository,
        _medications = medicationRepository,
        _scheduler = notificationScheduler;

  final PersonalizationRepository _personalization;
  final MedicationRepository _medications;
  final NotificationScheduler _scheduler;

  Future<Medication> call({
    required String uid,
    required String medId,
    int? shiftMinutes,
  }) async {
    final params = await _personalization.getParams(uid);
    final shift = shiftMinutes ??
        params?.suggestedTimeShifts[medId] ??
        PersonalizationEngine.defaultTimeShiftMinutes;
    final bounded = shift.clamp(
      -PersonalizationEngine.maxTimeShiftMinutes,
      PersonalizationEngine.maxTimeShiftMinutes,
    );

    final med = await _medications.getMedication(medId);
    if (med == null) {
      throw const MedicationNotFoundFailure();
    }

    final shiftedTimes = shiftUsageTimes(med.usageTimes, bounded);
    final updated = med.copyWith(usageTimes: shiftedTimes);
    final saved = await _medications.updateMedication(updated);
    await _scheduler.regenerateRemindersForMedication(medication: saved);

    await _personalization.applyTimeShift(
      uid: uid,
      medId: medId,
      shiftMinutes: bounded,
    );

    return saved;
  }
}
