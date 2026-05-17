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
  const ReminderAcknowledged({required this.reminderId, required this.medId});
  final String reminderId;
  final String medId; // Stok düşümü için gerekli (Phase 3.5)
}

final class ReminderSnoozed extends ReminderEvent {
  const ReminderSnoozed({
    required this.reminderId,
    required this.medId,
    this.snoozeMinutes = 10,
  });
  final String reminderId;
  final String medId;
  final int snoozeMinutes;
}

final class ReminderSnackbarConsumed extends ReminderEvent {
  const ReminderSnackbarConsumed();
}