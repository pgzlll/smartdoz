import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/medication.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../utils/constants/firestore_paths.dart';
import '../../utils/rrule/rrule_generator.dart';
import 'local_notification_service.dart';

/// Rolling-window reminder üretimi ve OS zamanlaması.
/// CLAUDE.md Kural 4: Rolling-window batch — bireysel scheduled job yok.
class NotificationScheduler {
  NotificationScheduler({
    required ReminderRepository reminderRepository,
    required LocalNotificationService notificationService,
    required FirebaseFirestore firestore,
  })  : _reminderRepo = reminderRepository,
        _notifService = notificationService,
        _firestore = firestore;

  final ReminderRepository _reminderRepo;
  final LocalNotificationService _notifService;
  final FirebaseFirestore _firestore;

  // ── Yeni İlaç İçin Reminder Oluştur ───────────────────────────────────────

  Future<void> generateRemindersForMedication({
    required Medication medication,
    int windowDays = 7,
  }) async {
    // İlaca ait schedule dokümanını bul
    final scheduleSnap = await _firestore
        .collection(FirestorePaths.schedules)
        .where('medId', isEqualTo: medication.id)
        .limit(1)
        .get();

    if (scheduleSnap.docs.isEmpty) return;

    final scheduleDoc = scheduleSnap.docs.first;
    final scheduleId = scheduleDoc.id;
    
    // EĞER Firestore'da rruleString yoksa veya güncellenmesi gerekiyorsa yeniden oluştur
    final rruleString = _buildRruleString(medication.usageTimes);

    final now = DateTime.now();
    final windowEnd = now.add(Duration(days: windowDays));

    final occurrences = RruleGenerator.generateOccurrences(
      rruleString: rruleString,
      from: now,
      to: windowEnd,
    );

    final reminders = occurrences
        .map((dt) => Reminder(
              id: '',
              uid: medication.uid,
              medId: medication.id,
              scheduleId: scheduleId,
              medicationName: medication.name,
              dosage: medication.dosage,
              plannedAt: dt,
              status: ReminderStatus.pending,
            ))
        .toList();

    // Firestore'a yaz
    await _reminderRepo.createReminders(reminders);

    // OS'a zamanla
    await _notifService.scheduleAll(reminders);
  }

  // ── İlaç Güncellenince Eski Reminder'ları Sil, Yenilerini Oluştur ─────────

  Future<void> regenerateRemindersForMedication({
    required Medication medication,
    int windowDays = 7,
  }) async {
    // Önce bu ilaca ait gelecekteki PENDING reminder'ları sil
    await _deletePendingReminders(medication.id);

    // Yenilerini oluştur
    await generateRemindersForMedication(
      medication: medication,
      windowDays: windowDays,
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
  }

  // ── Private Helpers ────────────────────────────────────────────────────────

  Future<void> _deletePendingReminders(String medId) async {
    final snap = await _firestore
        .collection(FirestorePaths.reminders)
        .where('medId', isEqualTo: medId)
        .where('status', isEqualTo: 'pending')
        .get();

    if (snap.docs.isEmpty) return;

    const chunkSize = 400;
    for (var i = 0; i < snap.docs.length; i += chunkSize) {
      final batch = _firestore.batch();
      final chunk = snap.docs.skip(i).take(chunkSize);
      for (final doc in chunk) {
        batch.delete(doc.reference);
        // OS bildirimini de iptal et
        await _notifService.cancelReminder(doc.id);
      }
      await batch.commit();
    }
  }

  /// Saatleri ve Dakikaları Dinamik Olarak Alan RRULE Oluşturucu
  String _buildRruleString(List<String> usageTimes) {
    // Saatleri topla (Örn: 08, 15)
    final hours = usageTimes
        .map((t) => int.parse(t.split(':')[0]))
        .toSet()
        .join(',');
    
    // Dakikaları topla (Örn: 00, 42)
    final minutes = usageTimes
        .map((t) => int.parse(t.split(':')[1]))
        .toSet()
        .join(',');

    // BYMINUTE=0 yerine BYMINUTE=$minutes kullanarak hatayı çözdük
    return 'FREQ=DAILY;BYHOUR=$hours;BYMINUTE=$minutes;BYSECOND=0';
  }
}