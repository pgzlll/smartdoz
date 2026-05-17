import '../entities/escalation_event.dart';

abstract interface class EscalationRepository {
  /// Bakıcı cihazı: kendisine yönlendirilmiş escalation olaylarını dinler.
  Stream<List<EscalationEvent>> watchForCaregiver(String caregiverUid);

  /// Aynı reminder için daha önce missed_dose escalation yazılmış mı?
  Future<bool> hasMissedEscalationForReminder({
    required String patientUid,
    required String reminderId,
  });

  /// MISSED relay — davranışsal içerik; ilaç adı/doz yok.
  Future<EscalationEvent> createMissedDoseEscalation({
    required String patientUid,
    required String reminderId,
    required String caregiverUid,
  });
}

sealed class EscalationFailure implements Exception {
  const EscalationFailure(this.message);
  final String message;
}

final class UnknownEscalationFailure extends EscalationFailure {
  const UnknownEscalationFailure(super.message);
}
