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
  }

  final GetRemindersForDayUseCase _getForDay;
  final AcknowledgeReminderUseCase _acknowledge;
  final SnoozeReminderUseCase _snooze;
  final DecrementStockUseCase _decrementStock;
  final LogDoseEventUseCase _logDoseEvent;

  Future<void> _onDaySelected(
      ReminderDaySelected event, Emitter<ReminderState> emit) async {
    emit(const ReminderLoading());
    await emit.onEach(
      _getForDay(uid: event.uid, day: event.day),
      onData: (List<Reminder> reminders) {
        
        // 🚀 İŞTE EKSİK OLAN VE BİLDİRİMLERİ ÇÖZEN SATIR BURASI!
        // Firestore'dan gelen ilaçları, yerel bildirim servisine alarm olarak kuruyoruz.
        LocalNotificationService.instance.scheduleAll(reminders);
        
        emit(ReminderLoaded(reminders: reminders, selectedDay: event.day));
      },
      onError: (e, _) => emit(ReminderError(e.toString())),
    );
  }

  Future<void> _onAcknowledged(
      ReminderAcknowledged event, Emitter<ReminderState> emit) async {
    // Mevcut state'i sakla — success sonrası hemen geri yükleyeceğiz (flicker fix)
    final previousState = state;

    try {
      await _acknowledge(event.reminderId);
      await _logDoseEvent(
        reminderId: event.reminderId,
        medId: event.medId,
        action: DoseEventAction.taken,
      );
      await LocalNotificationService.instance.cancelReminder(event.reminderId);

      // Stok düşümü "best-effort" — CLAUDE.md Rule 10: FSM'yi etkilemez
      try {
        await _decrementStock(event.medId);
      } catch (e, st) {
        // Hata gizlenmez — console'da görünür
        debugPrint('[STOCK ERROR] medId="${event.medId}" → $e\n$st');
      }

      emit(const ReminderActionSuccess('İlaç alındı olarak işaretlendi. ✓'));

      // Firestore stream güncellenene kadar mevcut listeyi göster (flicker fix)
      if (previousState is ReminderLoaded) {
        emit(previousState);
      }
    } on ReminderFailure catch (e) {
      emit(ReminderError(e.message));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<void> _onSnoozed(
      ReminderSnoozed event, Emitter<ReminderState> emit) async {
    try {
      // 1. Firestore veritabanını "Ertelendi" olarak güncelle
      await _snooze(
        reminderId: event.reminderId,
        snoozeMinutes: event.snoozeMinutes,
      );
      await _logDoseEvent(
        reminderId: event.reminderId,
        medId: event.medId,
        action: DoseEventAction.snoozed,
      );

      // 2. Eski bildirimi telefondan iptal et.
      // (Yeni saat için bildirim kurmamıza gerek yok, çünkü üstte veritabanı 
      // güncellendiği an _onDaySelected tekrar tetiklenecek ve yeni saatiyle otomatik kurulacak!)
      await LocalNotificationService.instance.cancelReminder(event.reminderId);

      emit(ReminderActionSuccess(
          '${event.snoozeMinutes} dakika sonra hatırlatılacak.'));
    } on ReminderFailure catch (e) {
      emit(ReminderError(e.message));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }
}