import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';
import '../../models/personalization_params_model.dart';

class AnalyticsMedReminderRow {
  const AnalyticsMedReminderRow({
    required this.medId,
    required this.status,
    required this.snoozeCount,
    required this.plannedAt,
    required this.ackedAt,
  });

  final String medId;
  final String status;
  final int snoozeCount;
  final DateTime plannedAt;
  final DateTime? ackedAt;
}

class FirestorePersonalizationDatasource {
  FirestorePersonalizationDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _paramsRef(String uid) =>
      _firestore.collection(FirestorePaths.personalizationParams).doc(uid);

  Stream<PersonalizationParamsModel?> watchParams(String uid) {
    return _paramsRef(uid).snapshots().map((snap) {
      if (!snap.exists) return null;
      return PersonalizationParamsModel.fromFirestore(snap);
    });
  }

  Future<PersonalizationParamsModel?> getParams(String uid) async {
    final snap = await _paramsRef(uid).get();
    if (!snap.exists) return null;
    return PersonalizationParamsModel.fromFirestore(snap);
  }

  Future<void> setParams(PersonalizationParamsModel model) async {
    await _paramsRef(model.uid).set(model.toFirestore(), SetOptions(merge: true));
  }

  Future<void> updateAppliedFields({
    required String uid,
    required Map<String, dynamic> fields,
  }) async {
    await _paramsRef(uid).set(
      {
        ...fields,
        'lastUpdated': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<List<AnalyticsMedReminderRow>> getMedReminderRows({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.reminders)
        .where('uid', isEqualTo: uid)
        .where('plannedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('plannedAt', isLessThanOrEqualTo: Timestamp.fromDate(to))
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      final plannedRaw = data['plannedAt'];
      final ackedRaw = data['ackedAt'];
      return AnalyticsMedReminderRow(
        medId: (data['medId'] as String?) ?? '',
        status: (data['status'] as String?) ?? 'pending',
        snoozeCount: (data['snoozeCount'] as num?)?.toInt() ?? 0,
        plannedAt: plannedRaw is Timestamp
            ? plannedRaw.toDate()
            : DateTime.fromMillisecondsSinceEpoch(0),
        ackedAt: ackedRaw is Timestamp ? ackedRaw.toDate() : null,
      );
    }).where((r) => r.medId.isNotEmpty).toList(growable: false);
  }

  Future<int> countTrailingMissedReminders({
    required String uid,
    int limit = 20,
  }) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.reminders)
        .where('uid', isEqualTo: uid)
        .orderBy('plannedAt', descending: true)
        .limit(limit)
        .get();

    var count = 0;
    for (final doc in snapshot.docs) {
      final status = doc.data()['status'] as String? ?? '';
      if (status == 'missed') {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  Future<void> setScheduleSecondaryReminder({
    required String uid,
    required String medId,
    required bool enabled,
  }) async {
    final schedules = await _firestore
        .collection(FirestorePaths.schedules)
        .where('uid', isEqualTo: uid)
        .where('medId', isEqualTo: medId)
        .get();
    final batch = _firestore.batch();
    for (final doc in schedules.docs) {
      batch.update(doc.reference, {
        'secondaryReminderEnabled': enabled,
        'secondaryReminderLeadMinutes':
            PersonalizationEngineConstants.secondaryReminderLeadMinutes,
      });
    }
    if (schedules.docs.isNotEmpty) {
      await batch.commit();
    }
  }
}

/// Datasource içi sabitler — domain engine ile uyumlu.
abstract final class PersonalizationEngineConstants {
  static const int secondaryReminderLeadMinutes = 15;
}
