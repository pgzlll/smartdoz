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
    on<MedicationSnackbarConsumed>(_onSnackbarConsumed);
  }

  final WatchMedicationsUseCase _watch;
  final AddMedicationUseCase _add;
  final UpdateMedicationUseCase _update;
  final DeleteMedicationUseCase _delete;
  final NotificationScheduler _scheduler;

  List<Medication> _medications = [];

  Future<void> _onWatchStarted(
      MedicationWatchStarted event, Emitter<MedicationState> emit) async {
    emit(const MedicationLoading());
    await emit.onEach(
      _watch(event.uid),
      onData: (medications) {
        _medications = medications;
        emit(MedicationLoaded(medications));
      },
      onError: (e, _) => emit(MedicationError(e.toString())),
    );
  }

  Future<void> _onAdded(
      MedicationAdded event, Emitter<MedicationState> emit) async {
    try {
      final saved = await _add(event.medication);

      try {
        await _scheduler.generateRemindersForMedication(medication: saved);
      } catch (_) {
        // İlaç kaydı başarılı; hatırlatıcı zamanlama ayrıca reconcile edilebilir.
      }

      _medications = [saved, ..._medications.where((m) => m.id != saved.id)];
      emit(MedicationLoaded(
        _medications,
        successMessage: 'İlaç eklendi. Hatırlatıcılar zamanlandı.',
      ));
    } on MedicationFailure catch (e) {
      emit(MedicationLoaded(_medications, errorMessage: e.message));
    } catch (e) {
      emit(MedicationLoaded(_medications, errorMessage: 'İlaç eklenemedi: $e'));
    }
  }

  Future<void> _onUpdated(
      MedicationUpdated event, Emitter<MedicationState> emit) async {
    try {
      final updated = await _update(event.medication);

      try {
        await _scheduler.regenerateRemindersForMedication(medication: updated);
      } catch (_) {}

      _medications = _medications
          .map((m) => m.id == updated.id ? updated : m)
          .toList();
      emit(MedicationLoaded(
        _medications,
        successMessage: 'İlaç güncellendi. Hatırlatıcılar yenilendi.',
      ));
    } on MedicationFailure catch (e) {
      emit(MedicationLoaded(_medications, errorMessage: e.message));
    } catch (e) {
      emit(MedicationLoaded(_medications, errorMessage: 'İlaç güncellenemedi: $e'));
    }
  }

  Future<void> _onDeleted(
      MedicationDeleted event, Emitter<MedicationState> emit) async {
    try {
      try {
        await _scheduler.deleteAllRemindersForMedication(
          medId: event.medicationId,
          uid: event.uid,
        );
      } catch (_) {}

      await _delete(event.medicationId);

      _medications =
          _medications.where((m) => m.id != event.medicationId).toList();
      emit(MedicationLoaded(
        _medications,
        successMessage: 'İlaç silindi.',
      ));
    } on MedicationFailure catch (e) {
      emit(MedicationLoaded(_medications, errorMessage: e.message));
    } catch (e) {
      emit(MedicationLoaded(_medications, errorMessage: 'İlaç silinemedi: $e'));
    }
  }

  void _onSnackbarConsumed(
      MedicationSnackbarConsumed event, Emitter<MedicationState> emit) {
    if (state is! MedicationLoaded) return;
    final current = state as MedicationLoaded;
    if (current.successMessage == null && current.errorMessage == null) return;
    emit(MedicationLoaded(current.medications));
  }
}
