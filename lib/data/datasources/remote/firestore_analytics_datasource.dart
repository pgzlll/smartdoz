import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';

class AnalyticsReminderRow {
  const AnalyticsReminderRow({
    required this.status,
    required this.snoozeCount,
  });

  final String status;
  final int snoozeCount;
}

class AnalyticsDoseEventRow {
  const AnalyticsDoseEventRow({required this.action});
  final String action;
}

class FirestoreAnalyticsDatasource {
  FirestoreAnalyticsDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Stream<List<AnalyticsReminderRow>> watchReminderRows({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _firestore
        .collection(FirestorePaths.reminders)
        .where('uid', isEqualTo: uid)
        .where('plannedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('plannedAt', isLessThanOrEqualTo: Timestamp.fromDate(to))
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return AnalyticsReminderRow(
          status: (data['status'] as String?) ?? 'pending',
          snoozeCount: (data['snoozeCount'] as num?)?.toInt() ?? 0,
        );
      }).toList(growable: false);
    });
  }

  Future<List<AnalyticsReminderRow>> getReminderRows({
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
      return AnalyticsReminderRow(
        status: (data['status'] as String?) ?? 'pending',
        snoozeCount: (data['snoozeCount'] as num?)?.toInt() ?? 0,
      );
    }).toList(growable: false);
  }

  Stream<List<AnalyticsDoseEventRow>> watchDoseEventRows({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _firestore
        .collection(FirestorePaths.doseEvents)
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final eventAtRaw = data['eventAt'];
        final eventAt = eventAtRaw is Timestamp ? eventAtRaw.toDate() : null;
        if (eventAt == null || eventAt.isBefore(from) || eventAt.isAfter(to)) {
          return null;
        }
        return AnalyticsDoseEventRow(
          action: (data['action'] as String?) ?? '',
        );
      }).whereType<AnalyticsDoseEventRow>().toList(growable: false);
    });
  }

  Future<List<AnalyticsDoseEventRow>> getDoseEventRows({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.doseEvents)
        .where('uid', isEqualTo: uid)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      final eventAtRaw = data['eventAt'];
      final eventAt = eventAtRaw is Timestamp ? eventAtRaw.toDate() : null;
      if (eventAt == null || eventAt.isBefore(from) || eventAt.isAfter(to)) {
        return null;
      }
      return AnalyticsDoseEventRow(
        action: (data['action'] as String?) ?? '',
      );
    }).whereType<AnalyticsDoseEventRow>().toList(growable: false);
  }

  Future<void> upsertAnalyticsDaily({
    required String uid,
    required DateTime date,
    required int plannedCount,
    required int takenCount,
    required int missedCount,
    required int skippedCount,
    required int snoozeCount,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    final dayString =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final docId = '${uid}_$dayString';

    final adherenceRate = plannedCount == 0 ? 0.0 : takenCount / plannedCount;

    await _firestore.collection(FirestorePaths.analyticsDaily).doc(docId).set({
      'uid': uid,
      'date': dayString,
      'plannedCount': plannedCount,
      'takenCount': takenCount,
      'missedCount': missedCount,
      'skippedCount': skippedCount,
      'snoozeCount': snoozeCount,
      'adherenceRate': adherenceRate,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
