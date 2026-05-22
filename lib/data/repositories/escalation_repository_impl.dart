import '../../domain/entities/escalation_event.dart';
import '../../domain/repositories/escalation_repository.dart';
import '../datasources/remote/firestore_escalation_datasource.dart';

class EscalationRepositoryImpl implements EscalationRepository {
  EscalationRepositoryImpl({required FirestoreEscalationDatasource datasource})
      : _datasource = datasource;

  final FirestoreEscalationDatasource _datasource;

  @override
  Stream<List<EscalationEvent>> watchForCaregiver(String caregiverUid) {
    return _datasource
        .watchForCaregiver(caregiverUid)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<bool> hasMissedEscalationForReminder({
    required String patientUid,
    required String reminderId,
  }) =>
      _datasource.hasMissedEscalationForReminder(
        patientUid: patientUid,
        reminderId: reminderId,
      );

  @override
  Future<EscalationEvent> createMissedDoseEscalation({
    required String patientUid,
    required String reminderId,
    required String caregiverUid,
  }) async {
    final model = await _datasource.createMissedDoseEscalation(
      patientUid: patientUid,
      reminderId: reminderId,
      caregiverUid: caregiverUid,
    );
    return model.toEntity();
  }

  @override
  Future<EscalationEvent> createPatternEscalation({
    required String patientUid,
    required String caregiverUid,
    required EscalationReason reason,
    int? consecutiveMissed,
    double? adherenceRate,
  }) async {
    final model = await _datasource.createPatternEscalation(
      patientUid: patientUid,
      caregiverUid: caregiverUid,
      reason: reason,
      consecutiveMissed: consecutiveMissed,
      adherenceRate: adherenceRate,
    );
    return model.toEntity();
  }

  @override
  Future<bool> hasRecentEscalationForReason({
    required String patientUid,
    required EscalationReason reason,
    required Duration within,
  }) =>
      _datasource.hasRecentEscalationForReason(
        patientUid: patientUid,
        reason: reason,
        within: within,
      );
}
