import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/escalation_event.dart';
import '../../../utils/constants/firestore_paths.dart';
import '../../models/escalation_event_model.dart';

class FirestoreEscalationDatasource {
  FirestoreEscalationDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection(FirestorePaths.escalationEvents);

  Stream<List<EscalationEventModel>> watchForCaregiver(String caregiverUid) {
    return _ref
        .where('notifiedCaregiverUid', isEqualTo: caregiverUid)
        .orderBy('triggeredAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (s) =>
              s.docs.map((d) => EscalationEventModel.fromFirestore(d)).toList(),
        );
  }

  Future<bool> hasMissedEscalationForReminder({
    required String patientUid,
    required String reminderId,
  }) async {
    final snap = await _ref
        .where('uid', isEqualTo: patientUid)
        .where('reminderId', isEqualTo: reminderId)
        .where('reason', isEqualTo: 'missed_dose')
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<EscalationEventModel> createMissedDoseEscalation({
    required String patientUid,
    required String reminderId,
    required String caregiverUid,
  }) async {
    final now = DateTime.now();
    final ref = _ref.doc();
    final model = EscalationEventModel(
      id: ref.id,
      uid: patientUid,
      triggeredAt: now,
      reason: EscalationReason.missedDose,
      reminderId: reminderId,
      notifiedCaregiverUid: caregiverUid,
      caregiverNotified: true,
      notifiedAt: now,
    );
    await ref.set(model.toFirestore());
    return model;
  }

  Future<bool> hasRecentEscalationForReason({
    required String patientUid,
    required EscalationReason reason,
    required Duration within,
  }) async {
    final since = DateTime.now().subtract(within);
    final snap = await _ref
        .where('uid', isEqualTo: patientUid)
        .where('reason', isEqualTo: EscalationEventModel.reasonToStorage(reason))
        .where('triggeredAt', isGreaterThan: Timestamp.fromDate(since))
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<EscalationEventModel> createPatternEscalation({
    required String patientUid,
    required String caregiverUid,
    required EscalationReason reason,
    int? consecutiveMissed,
    double? adherenceRate,
  }) async {
    final now = DateTime.now();
    final ref = _ref.doc();
    final model = EscalationEventModel(
      id: ref.id,
      uid: patientUid,
      triggeredAt: now,
      reason: reason,
      notifiedCaregiverUid: caregiverUid,
      consecutiveMissed: consecutiveMissed,
      adherenceRate: adherenceRate,
      caregiverNotified: true,
      notifiedAt: now,
    );
    await ref.set(model.toFirestore());
    return model;
  }
}
