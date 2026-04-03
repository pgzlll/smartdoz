part of 'reminder_bloc.dart';

sealed class ReminderState {
  const ReminderState();
}

final class ReminderInitial extends ReminderState {
  const ReminderInitial();
}

final class ReminderLoading extends ReminderState {
  const ReminderLoading();
}

final class ReminderLoaded extends ReminderState {
  const ReminderLoaded({
    required this.reminders,
    required this.selectedDay,
  });
  final List<Reminder> reminders;
  final DateTime selectedDay;
}

final class ReminderError extends ReminderState {
  const ReminderError(this.message);
  final String message;
}

final class ReminderActionSuccess extends ReminderState {
  const ReminderActionSuccess(this.message);
  final String message;
}