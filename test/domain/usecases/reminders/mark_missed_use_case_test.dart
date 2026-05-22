import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/escalation_event.dart';
import 'package:smartdoz/domain/entities/reminder.dart';
import 'package:smartdoz/domain/entities/user.dart';
import 'package:smartdoz/domain/repositories/auth_repository.dart';
import 'package:smartdoz/domain/repositories/escalation_repository.dart';
import 'package:smartdoz/domain/repositories/reminder_repository.dart';
import 'package:smartdoz/domain/usecases/reminders/mark_missed_use_case.dart';

class _FakeReminderRepo implements ReminderRepository {
  Reminder? reminder;
  String? markedId;

  @override
  Future<void> createReminders(List<Reminder> reminders) async {}

  @override
  Future<Reminder?> getReminder(String reminderId) async => reminder;

  @override
  Future<void> markAcked(String reminderId) async {}

  @override
  Future<void> markMissed(String reminderId) async {
    markedId = reminderId;
  }

  @override
  Future<void> markNotified(String reminderId) async {}

  @override
  Future<void> markSnoozed({
    required String reminderId,
    required DateTime snoozedUntil,
  }) async {}

  @override
  Stream<List<Reminder>> watchRemindersForRange({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) =>
      const Stream.empty();
}

class _FakeAuthRepo implements AuthRepository {
  _FakeAuthRepo(this.user);
  final AppUser? user;

  @override
  Stream<AppUser?> get authStateChanges => const Stream.empty();

  @override
  Future<AppUser?> getCurrentUser() async => user;

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<AppUser> signInWithGoogle() => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> updateUserProfile({
    String? displayName,
    NotificationPrefs? notificationPrefs,
    CaregiverContact? caregiverContact,
  }) =>
      throw UnimplementedError();
}

class _FakeEscalationRepo implements EscalationRepository {
  bool created = false;

  @override
  Future<EscalationEvent> createMissedDoseEscalation({
    required String patientUid,
    required String reminderId,
    required String caregiverUid,
  }) async {
    created = true;
    return EscalationEvent(
      id: 'e1',
      uid: patientUid,
      triggeredAt: DateTime.now(),
      reason: EscalationReason.missedDose,
      reminderId: reminderId,
      notifiedCaregiverUid: caregiverUid,
      caregiverNotified: true,
    );
  }

  @override
  Future<bool> hasMissedEscalationForReminder({
    required String patientUid,
    required String reminderId,
  }) async =>
      false;

  @override
  Stream<List<EscalationEvent>> watchForCaregiver(String caregiverUid) =>
      const Stream.empty();

  @override
  Future<EscalationEvent> createPatternEscalation({
    required String patientUid,
    required String caregiverUid,
    required EscalationReason reason,
    int? consecutiveMissed,
    double? adherenceRate,
  }) async =>
      EscalationEvent(
        id: 'pattern',
        uid: patientUid,
        triggeredAt: DateTime.now(),
        reason: reason,
        notifiedCaregiverUid: caregiverUid,
        caregiverNotified: true,
      );

  @override
  Future<bool> hasRecentEscalationForReason({
    required String patientUid,
    required EscalationReason reason,
    required Duration within,
  }) async =>
      false;
}

void main() {
  late _FakeReminderRepo reminders;
  late _FakeAuthRepo auth;
  late _FakeEscalationRepo escalation;
  late MarkMissedUseCase useCase;

  setUp(() {
    reminders = _FakeReminderRepo();
    escalation = _FakeEscalationRepo();
    auth = _FakeAuthRepo(
      AppUser(
        uid: 'patient1',
        email: 'p@test.com',
        displayName: 'Patient',
        notificationPrefs: const NotificationPrefs(
          missedCheckEnabled: true,
          notifyCaregiverOnMissed: true,
          missedGraceMinutes: 15,
        ),
        caregiverContact: const CaregiverContact(
          name: 'Care',
          consentGiven: true,
          linkedCaregiverUid: 'caregiver1',
        ),
        createdAt: DateTime(2024),
      ),
    );
    useCase = MarkMissedUseCase(
      reminderRepository: reminders,
      authRepository: auth,
      escalationRepository: escalation,
    );
  });

  test('marks missed and creates escalation when grace elapsed', () async {
    reminders.reminder = Reminder(
      id: 'r1',
      uid: 'patient1',
      medId: 'm1',
      scheduleId: 's1',
      medicationName: 'Aspirin',
      dosage: '100mg',
      plannedAt: DateTime.now().subtract(const Duration(hours: 1)),
      status: ReminderStatus.pending,
    );

    final applied = await useCase(reminderId: 'r1');

    expect(applied, isTrue);
    expect(reminders.markedId, 'r1');
    expect(escalation.created, isTrue);
  });

  test('does not mark when grace not elapsed', () async {
    reminders.reminder = Reminder(
      id: 'r2',
      uid: 'patient1',
      medId: 'm1',
      scheduleId: 's1',
      medicationName: 'Aspirin',
      dosage: '100mg',
      plannedAt: DateTime.now(),
      status: ReminderStatus.pending,
    );

    final applied = await useCase(reminderId: 'r2');

    expect(applied, isFalse);
    expect(reminders.markedId, isNull);
  });
}
