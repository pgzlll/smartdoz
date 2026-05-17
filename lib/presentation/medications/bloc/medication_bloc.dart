import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/medication.dart';
import '../../../domain/repositories/medication_repository.dart';
import '../../../domain/usecases/medications/add_medication_use_case.dart';
import '../../../domain/usecases/medications/delete_medication_use_case.dart';
import '../../../domain/usecases/medications/update_medication_use_case.dart';
import '../../../domain/usecases/medications/watch_medications_use_case.dart';
import '../../../services/notification/notification_scheduler.dart';

part 'medication_event.dart';
part 'medication_state.dart';

class MedicationBloc extends Bloc<MedicationEvent, MedicationState> {
  MedicationBloc({
    required WatchMedicationsUseCase watchMedications,
    required AddMedicationUseCase addMedication,
    required UpdateMedicationUseCase updateMedication,
    required DeleteMedicationUseCase deleteMedication,
    required NotificationScheduler scheduler,
  })  : _watch = watchMedications,
        _add = addMedication,
        _update = updateMedication,
        _delete = deleteMedication,
        _scheduler = scheduler,
        super(const MedicationInitial()) {
    on<MedicationWatchStarted>(_onWatchStarted);
    on<MedicationAdded>(_onAdded);
    on<MedicationUpdated>(_onUpdated);
    on<MedicationDeleted>(_onDeleted);
  }

  final WatchMedicationsUseCase _watch;
  final AddMedicationUseCase _add;
  final UpdateMedicationUseCase _update;
  final DeleteMedicationUseCase _delete;
  final NotificationScheduler _scheduler;

  Future<void> _onWatchStarted(
      MedicationWatchStarted event, Emitter<MedicationState> emit) async {
    emit(const MedicationLoading());
    await emit.onEach(
      _watch(event.uid),
      onData: (medications) => emit(MedicationLoaded(medications)),
      onError: (e, _) => emit(MedicationError(e.toString())),
    );
  }

  Future<void> _onAdded(
      MedicationAdded event, Emitter<MedicationState> emit) async {
    try {
      // 1. Firestore'a ilaç kaydet, ID'li halini al
      final saved = await _add(event.medication);

      // 2. Schedule datasource'tan ilacın scheduleId'sini al
      //    (addMedication batch içinde schedules/ dokümanı da yazıyor)
      //    NotificationScheduler Firestore'dan scheduleId'yi bulur
      await _scheduler.generateRemindersForMedication(
        medication: saved,
      );

      final currentMeds = state is MedicationLoaded ? (state as MedicationLoaded).medications : <Medication>[];
      emit(const MedicationActionSuccess('İlaç başarıyla eklendi.'));
      emit(MedicationLoaded(currentMeds));
    } on MedicationFailure catch (e) {
      emit(MedicationError(e.message));
    } catch (e) {
      emit(MedicationError(e.toString()));
    }
  }

  Future<void> _onUpdated(
      MedicationUpdated event, Emitter<MedicationState> emit) async {
    try {
      final updated = await _update(event.medication);

      // Güncelleme sonrası eski reminder'ları temizle, yenilerini oluştur
      await _scheduler.regenerateRemindersForMedication(
        medication: updated,
      );

      final currentMeds = state is MedicationLoaded ? (state as MedicationLoaded).medications : <Medication>[];
      emit(const MedicationActionSuccess('İlaç güncellendi.'));
      emit(MedicationLoaded(currentMeds));
    } on MedicationFailure catch (e) {
      emit(MedicationError(e.message));
    } catch (e) {
      emit(MedicationError(e.toString()));
    }
  }

  Future<void> _onDeleted(
      MedicationDeleted event, Emitter<MedicationState> emit) async {
    try {
      // Önce ilaçla ilgili tüm hatırlatıcıları ve OS alarmlarını temizle
      await _scheduler.deleteAllRemindersForMedication(
        event.medicationId,
        uid: event.uid,
      );
      
      // Sonra ilacı ve schedule'ı sil
      await _delete(event.medicationId);
      
      final currentMeds = state is MedicationLoaded ? (state as MedicationLoaded).medications : <Medication>[];
      emit(const MedicationActionSuccess('İlaç silindi.'));
      emit(MedicationLoaded(currentMeds));
    } on MedicationFailure catch (e) {
      emit(MedicationError(e.message));
    } catch (e) {
      emit(MedicationError(e.toString()));
    }
  }
}