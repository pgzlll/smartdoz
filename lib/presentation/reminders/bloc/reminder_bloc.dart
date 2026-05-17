import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/dose_event.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/repositories/reminder_repository.dart';
import '../../../domain/usecases/reminders/acknowledge_reminder_use_case.dart';
import '../../../domain/usecases/reminders/get_reminders_for_day_use_case.dart';
import '../../../domain/usecases/reminders/log_dose_event_use_case.dart';
import '../../../domain/usecases/reminders/snooze_reminder_use_case.dart';
import '../../../domain/usecases/stock/decrement_stock_use_case.dart';
import '../../../services/notification/local_notification_service.dart';

part 'reminder_event.dart';
part 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  ReminderBloc({
    required GetRemindersForDayUseCase getRemindersForDay,
    required AcknowledgeReminderUseCase acknowledgeReminder,
    required SnoozeReminderUseCase snoozeReminder,
    required DecrementStockUseCase decrementStock,
    required LogDoseEventUseCase logDoseEvent,
  })  : _getForDay = getRemindersForDay,
        _acknowledge = acknowledgeReminder,
        _snooze = snoozeReminder,
        _decrementStock = decrementStock,
        _logDoseEvent = logDoseEvent,
        super(const ReminderInitial()) {
    on<ReminderDaySelected>(_onDaySelected);
    on<ReminderAcknowledged>(_onAcknowledged);
    on<ReminderSnoozed>(_onSnoozed);
    on<ReminderSnackbarConsumed>(_onSnackbarConsumed);
  }

  final GetRemindersForDayUseCase _getForDay;
  final AcknowledgeReminderUseCase _acknowledge;
  final SnoozeReminderUseCase _snooze;
  final DecrementStockUseCase _decrementStock;
  final LogDoseEventUseCase _logDoseEvent;

  List<Reminder> _reminders = [];
  DateTime _selectedDay = DateTime.now();

  Future<void> _onDaySelected(
      ReminderDaySelected event, Emitter<ReminderState> emit) async {
    _selectedDay = event.day;
    emit(const ReminderLoading());
    await emit.onEach(
      _getForDay(uid: event.uid, day: event.day),
      onData: (List<Reminder> reminders) {
        _reminders = reminders;
        LocalNotificationService.instance.scheduleAll(reminders);
        emit(ReminderLoaded(reminders: reminders, selectedDay: event.day));
      },
      onError: (e, _) => emit(ReminderError(e.toString())),
    );
  }

  Future<void> _onAcknowledged(
      ReminderAcknowledged event, Emitter<ReminderState> emit) async {
    try {
      await _acknowledge(event.reminderId);
      await _logDoseEvent(
        reminderId: event.reminderId,
        medId: event.medId,
        action: DoseEventAction.taken,
      );
      await LocalNotificationService.instance.cancelReminder(event.reminderId);

      try {
        await _decrementStock(event.medId);
      } catch (e, st) {
        debugPrint('[STOCK ERROR] medId="${event.medId}" → $e\n$st');
      }

      emit(ReminderLoaded(
        reminders: _reminders,
        selectedDay: _selectedDay,
        successMessage: 'İlaç alındı olarak işaretlendi. ✓',
      ));
    } on ReminderFailure catch (e) {
      emit(ReminderLoaded(
        reminders: _reminders,
        selectedDay: _selectedDay,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(ReminderLoaded(
        reminders: _reminders,
        selectedDay: _selectedDay,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSnoozed(
      ReminderSnoozed event, Emitter<ReminderState> emit) async {
    try {
      await _snooze(
        reminderId: event.reminderId,
        snoozeMinutes: event.snoozeMinutes,
      );
      await _logDoseEvent(
        reminderId: event.reminderId,
        medId: event.medId,
        action: DoseEventAction.snoozed,
      );
      await LocalNotificationService.instance.cancelReminder(event.reminderId);

      emit(ReminderLoaded(
        reminders: _reminders,
        selectedDay: _selectedDay,
        successMessage:
            '${event.snoozeMinutes} dakika sonra hatırlatılacak.',
      ));
    } on ReminderFailure catch (e) {
      emit(ReminderLoaded(
        reminders: _reminders,
        selectedDay: _selectedDay,
        errorMessage: e.message,
      ));
    } catch (e) {
      emit(ReminderLoaded(
        reminders: _reminders,
        selectedDay: _selectedDay,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onSnackbarConsumed(
      ReminderSnackbarConsumed event, Emitter<ReminderState> emit) {
    if (state is! ReminderLoaded) return;
    final current = state as ReminderLoaded;
    if (current.successMessage == null && current.errorMessage == null) return;
    emit(ReminderLoaded(
      reminders: current.reminders,
      selectedDay: current.selectedDay,
    ));
  }
}
