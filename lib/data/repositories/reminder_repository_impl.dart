import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../datasources/remote/firestore_reminder_datasource.dart';
import '../models/reminder_model.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl({required FirestoreReminderDatasource datasource})
      : _datasource = datasource;

  final FirestoreReminderDatasource _datasource;

  @override
  Stream<List<Reminder>> watchRemindersForRange({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _datasource
        .watchRemindersForRange(uid: uid, from: from, to: to)
        .map((models) => models.map((m) => m.toEntity()).toList())
        .handleError((e) => throw _mapError(e));
  }

  @override
  Future<Reminder?> getReminder(String reminderId) async {
    try {
      final model = await _datasource.getReminder(reminderId);
      return model?.toEntity();
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> createReminders(List<Reminder> reminders) async {
    try {
      final models = reminders.map(ReminderModel.fromEntity).toList();
      await _datasource.createReminders(models);
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> markNotified(String reminderId) async {
    await _datasource.updateStatus(reminderId, {
      'status': ReminderStatus.notified.name,
      'sentAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markAcked(String reminderId) async {
    await _datasource.updateStatus(reminderId, {
      'status': ReminderStatus.acked.name,
      'ackedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markSnoozed({
    required String reminderId,
    required DateTime snoozedUntil,
  }) async {
    final existing = await getReminder(reminderId);
    final update = <String, dynamic>{
      'status': ReminderStatus.snoozed.name,
      'snoozedUntil': Timestamp.fromDate(snoozedUntil),
      'plannedAt': Timestamp.fromDate(snoozedUntil),
      'snoozeCount': FieldValue.increment(1),
    };
    if (existing != null && existing.originalPlannedAt == null) {
      update['originalPlannedAt'] = Timestamp.fromDate(existing.plannedAt);
    }
    await _datasource.updateStatus(reminderId, update);
  }

  @override
  Future<void> markMissed(String reminderId) async {
    await _datasource.updateStatus(reminderId, {
      'status': ReminderStatus.missed.name,
      'missedAt': FieldValue.serverTimestamp(),
    });
  }

  ReminderFailure _mapError(Object e) {
    if (e is ReminderFailure) return e;
    if (e is FirebaseException && e.code == 'not-found') {
      return const ReminderNotFoundFailure();
    }
    return UnknownReminderFailure(e.toString());
  }
}