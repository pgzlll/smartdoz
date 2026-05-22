import '../../repositories/personalization_repository.dart';
import '../../../services/notification/notification_scheduler.dart';
import '../../repositories/medication_repository.dart';

/// İkincil hatırlatıcı önerisini onaylar — schedule bayrağı + gelecek bildirimler.
class ConfirmSecondaryReminderSuggestionUseCase {
  ConfirmSecondaryReminderSuggestionUseCase({
    required PersonalizationRepository personalizationRepository,
    required MedicationRepository medicationRepository,
    required NotificationScheduler notificationScheduler,
  })  : _personalization = personalizationRepository,
        _medications = medicationRepository,
        _scheduler = notificationScheduler;

  final PersonalizationRepository _personalization;
  final MedicationRepository _medications;
  final NotificationScheduler _scheduler;

  Future<void> call({
    required String uid,
    required String medId,
  }) async {
    await _personalization.applySecondaryReminder(uid: uid, medId: medId);

    final med = await _medications.getMedication(medId);
    if (med != null) {
      await _scheduler.regenerateRemindersForMedication(
        medication: med,
        secondaryReminderEnabled: true,
      );
    }
  }
}
