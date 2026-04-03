import '../../domain/entities/reminder.dart';

/// Reminder FSM geçiş kurallarını uygular.
/// Geçersiz geçişlerde exception fırlatır.
class ReminderFsm {
  static ReminderStatus transition({
    required ReminderStatus current,
    required ReminderStatus next,
  }) {
    final allowed = _allowedTransitions[current] ?? {};
    if (!allowed.contains(next)) {
      throw StateError(
        'Geçersiz FSM geçişi: $current → $next',
      );
    }
    return next;
  }

  static const _allowedTransitions = {
    ReminderStatus.pending: {ReminderStatus.notified},
    ReminderStatus.notified: {
      ReminderStatus.acked,
      ReminderStatus.snoozed,
      ReminderStatus.missed,
    },
    ReminderStatus.snoozed: {ReminderStatus.notified},
    // ACKED ve MISSED terminal state — geçiş yok
    ReminderStatus.acked: <ReminderStatus>{},
    ReminderStatus.missed: <ReminderStatus>{},
  };

  static bool isTerminal(ReminderStatus status) =>
      status == ReminderStatus.acked || status == ReminderStatus.missed;
}