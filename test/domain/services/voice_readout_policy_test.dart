import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/reminder.dart';
import 'package:smartdoz/domain/services/voice_readout_policy.dart';

Reminder _reminder({
  required String id,
  required String medId,
  required DateTime plannedAt,
  ReminderStatus status = ReminderStatus.pending,
}) {
  return Reminder(
    id: id,
    uid: 'u1',
    medId: medId,
    scheduleId: 's1',
    medicationName: 'Test',
    dosage: '1',
    plannedAt: plannedAt,
    status: status,
  );
}

void main() {
  test('prioritizeReminders puts voice readout meds first', () {
    final now = DateTime(2026, 5, 19, 10);
    final reminders = [
      _reminder(id: 'r1', medId: 'm-normal', plannedAt: now),
      _reminder(id: 'r2', medId: 'm-voice', plannedAt: now.add(const Duration(hours: 1))),
    ];

    final sorted = VoiceReadoutPolicy.prioritizeReminders(
      reminders: reminders,
      voiceReadoutMedIds: {'m-voice'},
      effectiveDue: (r) => r.plannedAt,
    );

    expect(sorted.first.medId, 'm-voice');
  });

  test('dueForProactiveReadout includes pending voice meds within window', () {
    final now = DateTime(2026, 5, 19, 10);
    final reminders = [
      _reminder(
        id: 'r1',
        medId: 'm-voice',
        plannedAt: now.add(const Duration(minutes: 30)),
      ),
      _reminder(
        id: 'r2',
        medId: 'm-other',
        plannedAt: now.add(const Duration(minutes: 20)),
      ),
    ];

    final due = VoiceReadoutPolicy.dueForProactiveReadout(
      reminders: reminders,
      voiceReadoutMedIds: {'m-voice'},
      effectiveDue: (r) => r.plannedAt,
      now: now,
    );

    expect(due.length, 1);
    expect(due.first.medId, 'm-voice');
  });
}
