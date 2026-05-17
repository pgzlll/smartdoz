import '../../entities/reminder.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/escalation_repository.dart';
import '../../repositories/reminder_repository.dart';

/// Grace süresi dolduktan sonra reminder'ı MISSED yapar;
/// koşullar uygunsa bakıcı relay için escalationEvents yazar.
class MarkMissedUseCase {
  MarkMissedUseCase({
    required ReminderRepository reminderRepository,
    required AuthRepository authRepository,
    required EscalationRepository escalationRepository,
  })  : _reminders = reminderRepository,
        _auth = authRepository,
        _escalation = escalationRepository;

  final ReminderRepository _reminders;
  final AuthRepository _auth;
  final EscalationRepository _escalation;

  Future<bool> call({required String reminderId}) async {
    final reminder = await _reminders.getReminder(reminderId);
    if (reminder == null) return false;

    if (!_isActionable(reminder.status)) return false;

    final user = await _auth.getCurrentUser();
    if (user == null) return false;

    final prefs = user.notificationPrefs;
    if (!prefs.missedCheckEnabled) return false;

    final doseTime = _effectiveDoseTime(reminder);
    final graceEnd =
        doseTime.add(Duration(minutes: prefs.missedGraceMinutes));
    if (DateTime.now().isBefore(graceEnd)) return false;

    await _reminders.markMissed(reminderId);

    if (_shouldNotifyCaregiver(user)) {
      final caregiverUid = user.caregiverContact!.linkedCaregiverUid!;
      final exists = await _escalation.hasMissedEscalationForReminder(
        patientUid: user.uid,
        reminderId: reminderId,
      );
      if (!exists) {
        await _escalation.createMissedDoseEscalation(
          patientUid: user.uid,
          reminderId: reminderId,
          caregiverUid: caregiverUid,
        );
      }
    }

    return true;
  }

  bool _isActionable(ReminderStatus status) =>
      status == ReminderStatus.pending ||
      status == ReminderStatus.notified ||
      status == ReminderStatus.snoozed;

  DateTime _effectiveDoseTime(Reminder reminder) {
    if (reminder.status == ReminderStatus.snoozed &&
        reminder.snoozedUntil != null) {
      return reminder.snoozedUntil!;
    }
    return reminder.plannedAt;
  }

  bool _shouldNotifyCaregiver(AppUser user) {
    final prefs = user.notificationPrefs;
    final contact = user.caregiverContact;
    if (!prefs.notifyCaregiverOnMissed) return false;
    if (contact == null) return false;
    if (!contact.consentGiven) return false;
    final uid = contact.linkedCaregiverUid;
    return uid != null && uid.isNotEmpty;
  }
}
