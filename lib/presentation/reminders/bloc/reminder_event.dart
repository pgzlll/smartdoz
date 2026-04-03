part of 'reminder_bloc.dart';

sealed class ReminderEvent {
  const ReminderEvent();
}

final class ReminderDaySelected extends ReminderEvent {
  const ReminderDaySelected({required this.uid, required this.day});
  final String uid;
  final DateTime day;
}

final class ReminderAcknowledged extends ReminderEvent {
  const ReminderAcknowledged(this.reminderId);
  final String reminderId;
}

final class ReminderSnoozed extends ReminderEvent {
  const ReminderSnoozed({
    required this.reminderId,
    this.snoozeMinutes = 10,
  });
  final String reminderId;
  final int snoozeMinutes;
}