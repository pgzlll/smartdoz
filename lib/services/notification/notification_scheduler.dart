import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/medication.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/ports/missed_check_port.dart';
import '../../utils/constants/firestore_paths.dart';
import '../../utils/rrule/rrule_generator.dart';
import '../../utils/rrule/rrule_string_builder.dart';
import 'local_notification_service.dart';

/// Rolling-window reminder üretimi ve OS zamanlaması.
/// CLAUDE.md Kural 4: Rolling-window batch — bireysel scheduled job yok.
class NotificationScheduler {
  NotificationScheduler({
    required ReminderRepository reminderRepository,
    required LocalNotificationService notificationService,
    required FirebaseFirestore firestore,
    required AuthRepository authRepository,
    required MissedCheckPort missedCheckScheduler,
  })  : _reminderRepo = reminderRepository,
        _notifService = notificationService,
        _firestore = firestore,
        _authRepo = authRepository,
        _missedScheduler = missedCheckScheduler;

  final ReminderRepository _reminderRepo;
  final LocalNotificationService _notifService;
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;
  final MissedCheckPort _missedScheduler;

  // ── Yeni İlaç İçin Reminder Oluştur ───────────────────────────────────────

  Future<void> generateRemindersForMedication({
    required Medication medication,
    int windowDays = 30,
    bool? secondaryReminderEnabled,
  }) async {
    // uid zorunlu — Firestore güvenlik kuralları uid filtresi gerektirir
    if (medication.uid.isEmpty) return;

    final scheduleSnap = await _firestore
        .collection(FirestorePaths.schedules)
        .where('uid', isEqualTo: medication.uid)
        .where('medId', isEqualTo: medication.id)
        .limit(1)
        .get();

    if (scheduleSnap.docs.isEmpty) return;

    final scheduleDoc = scheduleSnap.docs.first;
    final scheduleId = scheduleDoc.id;
    final scheduleData = scheduleDoc.data();
    final secondaryEnabled = secondaryReminderEnabled ??
        (scheduleData['secondaryReminderEnabled'] as bool? ?? false);
    final secondaryLead = (scheduleData['secondaryReminderLeadMinutes'] as num?)
            ?.toInt() ??
        15;

    final rruleString = _buildRruleString(medication.usageTimes);

    // Kayıt gecikmesinde bugünkü yakın saat kaçmasın diye 1 dk geriye bak.
    final now = DateTime.now();
    final from = now.subtract(const Duration(minutes: 1));
    final windowEnd = now.add(Duration(days: windowDays));

    final occurrences = RruleGenerator.generateOccurrences(
      rruleString: rruleString,
      from: from,
      to: windowEnd,
    );

    final reminders = occurrences
        .map((dt) => Reminder(
              id: _firestore.collection(FirestorePaths.reminders).doc().id,
              uid: medication.uid,
              medId: medication.id,
              scheduleId: scheduleId,
              medicationName: medication.name,
              dosage: medication.dosage,
              plannedAt: dt,
              originalPlannedAt: dt,
              status: ReminderStatus.pending,
            ))
        .toList();

    // Firestore'a yaz
    await _reminderRepo.createReminders(reminders);

    // OS'a zamanla
    await _notifService.scheduleAll(
      reminders,
      secondaryReminderEnabled: secondaryEnabled,
      secondaryLeadMinutes: secondaryLead,
    );
    await _scheduleMissedChecks(reminders);
  }

  // ── İlaç Güncellenince Eski Reminder'ları Sil, Yenilerini Oluştur ─────────

  Future<void> regenerateRemindersForMedication({
    required Medication medication,
    int windowDays = 30,
    bool secondaryReminderEnabled = false,
  }) async {
    // Onaylanmamış (pending/notified) tüm reminder'ları sil
    await _deletePendingReminders(
      medId: medication.id,
      uid: medication.uid,
    );

    // Yenilerini oluştur
    await generateRemindersForMedication(
      medication: medication,
      windowDays: windowDays,
      secondaryReminderEnabled: secondaryReminderEnabled,
    );
  }

  // ── Snooze Sonrası Yeniden Zamanla ────────────────────────────────────────

  /// CLAUDE.md Kural: SNOOZED → eski bildirim iptal, yeni bildirim zamanlanır.
  Future<void> rescheduleAfterSnooze({
    required Reminder reminder,
    required DateTime snoozedUntil,
  }) async {
    // Eski OS bildirimini iptal et
    await _notifService.cancelReminder(reminder.id);

    // Yeni saatte OS bildirimi zamanla
    final rescheduled = reminder.copyWith(
      plannedAt: snoozedUntil,
      status: ReminderStatus.pending,
    );
    await _notifService.scheduleReminder(rescheduled);
    final user = await _authRepo.getCurrentUser();
    if (user != null) {
      await _missedScheduler.scheduleForReminder(
        rescheduled,
        user.notificationPrefs,
      );
    }
  }

  // ── İlaç Silinince Tüm Reminder'ları Temizle ──────────────────────────────

  Future<void> deleteAllRemindersForMedication({
    required String medId,
    required String uid,
  }) async {
    if (uid.isEmpty) return;

    final snap = await _firestore
        .collection(FirestorePaths.reminders)
        .where('uid', isEqualTo: uid)
        .where('medId', isEqualTo: medId)
        .get();

    if (snap.docs.isEmpty) return;

    const chunkSize = 400;
    for (var i = 0; i < snap.docs.length; i += chunkSize) {
      final batch = _firestore.batch();
      final chunk = snap.docs.skip(i).take(chunkSize);
      for (final doc in chunk) {
        batch.delete(doc.reference);
        await _notifService.cancelReminder(doc.id);
        await _missedScheduler.cancelForReminder(doc.id);
      }
      await batch.commit();
    }
  }

  // ── Private Helpers ────────────────────────────────────────────────────────

  /// Pending/notified durumundaki reminder'ları sil — acked/missed geçmiş kayıtlar korunur.
  Future<void> _deletePendingReminders({
    required String medId,
    required String uid,
  }) async {
    if (uid.isEmpty) return;

    final snap = await _firestore
        .collection(FirestorePaths.reminders)
        .where('uid', isEqualTo: uid)
        .where('medId', isEqualTo: medId)
        .get();

    if (snap.docs.isEmpty) return;

    // Sadece işlemsiz (pending / notified) olanları sil
    final toDelete = snap.docs.where((doc) {
      final status = doc.data()['status'] as String? ?? 'pending';
      return status == 'pending' || status == 'notified';
    }).toList();

    if (toDelete.isEmpty) return;

    const chunkSize = 400;
    for (var i = 0; i < toDelete.length; i += chunkSize) {
      final batch = _firestore.batch();
      final chunk = toDelete.skip(i).take(chunkSize);
      for (final doc in chunk) {
        batch.delete(doc.reference);
        await _notifService.cancelReminder(doc.id);
        await _missedScheduler.cancelForReminder(doc.id);
      }
      await batch.commit();
    }
  }

  Future<void> _scheduleMissedChecks(List<Reminder> reminders) async {
    final user = await _authRepo.getCurrentUser();
    if (user == null) return;
    await _missedScheduler.scheduleAll(reminders, user.notificationPrefs);
  }

  String _buildRruleString(List<String> usageTimes) =>
      buildDailyRruleFromUsageTimes(usageTimes);
}