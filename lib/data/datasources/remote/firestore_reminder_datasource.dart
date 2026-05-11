import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';
import '../../models/reminder_model.dart';

class FirestoreReminderDatasource {
  FirestoreReminderDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _ref =>
      _firestore.collection(FirestorePaths.reminders);

  Stream<List<ReminderModel>> watchRemindersForRange({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _ref
        .where('uid', isEqualTo: uid)
        .where('plannedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('plannedAt', isLessThan: Timestamp.fromDate(to))
        .orderBy('plannedAt')
        .snapshots()
        .map((s) => s.docs.map((d) => ReminderModel.fromFirestore(d)).toList());
  }

  Future<ReminderModel?> getReminder(String id) async {
    final doc = await _ref.doc(id).get();
    if (!doc.exists) return null;
    return ReminderModel.fromFirestore(doc);
  }

  /// Batch ile reminder listesi yazar — rolling-window generation.
  Future<void> createReminders(List<ReminderModel> reminders) async {
    // Firestore batch max 500 doküman — chunk'lara böl
    const chunkSize = 400;
    for (var i = 0; i < reminders.length; i += chunkSize) {
      final chunk = reminders.skip(i).take(chunkSize).toList();
      final batch = _firestore.batch();
      for (final reminder in chunk) {
        final ref = reminder.id.isNotEmpty ? _ref.doc(reminder.id) : _ref.doc();
        batch.set(ref, ReminderModel(
          id: ref.id,
          uid: reminder.uid,
          medId: reminder.medId,
          scheduleId: reminder.scheduleId,
          medicationName: reminder.medicationName,
          dosage: reminder.dosage,
          plannedAt: reminder.plannedAt,
          originalPlannedAt: reminder.originalPlannedAt ?? reminder.plannedAt,
          status: reminder.status,
          sentAt: reminder.sentAt,
          ackedAt: reminder.ackedAt,
          snoozedUntil: reminder.snoozedUntil,
          snoozeCount: reminder.snoozeCount,
          missedAt: reminder.missedAt,
        ).toFirestore());
      }
      await batch.commit();
    }
  }

  Future<void> updateStatus(String id, Map<String, dynamic> fields) async {
    await _ref.doc(id).update(fields);
  }
}