import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/reminder.dart';
import '../../../domain/repositories/reminder_repository.dart';
import '../../../domain/usecases/reminders/acknowledge_reminder_use_case.dart';
import '../../../domain/usecases/reminders/get_reminders_for_day_use_case.dart';
import '../../../domain/usecases/reminders/snooze_reminder_use_case.dart';
import '../../../services/notification/local_notification_service.dart';
import '../../../services/notification/notification_scheduler.dart';

part 'reminder_event.dart';
part 'reminder_state.dart';

class ReminderBloc extends Bloc<ReminderEvent, ReminderState> {
  ReminderBloc({
    required GetRemindersForDayUseCase getRemindersForDay,
    required AcknowledgeReminderUseCase acknowledgeReminder,
    required SnoozeReminderUseCase snoozeReminder,
    required NotificationScheduler scheduler,
  })  : _getForDay = getRemindersForDay,
        _acknowledge = acknowledgeReminder,
        _snooze = snoozeReminder,
        _scheduler = scheduler, // di.dart bozulmasın diye tutuyoruz ama kullanmıyoruz
        super(const ReminderInitial()) {
    on<ReminderDaySelected>(_onDaySelected);
    on<ReminderAcknowledged>(_onAcknowledged);
    on<ReminderSnoozed>(_onSnoozed);
  }

  final GetRemindersForDayUseCase _getForDay;
  final AcknowledgeReminderUseCase _acknowledge;
  final SnoozeReminderUseCase _snooze;
  final NotificationScheduler _scheduler;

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
    try {
      await _acknowledge(event.reminderId);
      // Bildirimi telefondan sil
      await LocalNotificationService.instance.cancelReminder(event.reminderId);
      emit(const ReminderActionSuccess('İlaç alındı olarak işaretlendi. ✓'));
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