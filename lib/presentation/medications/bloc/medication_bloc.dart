import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/medication.dart';
import '../../../domain/repositories/medication_repository.dart';
import '../../../domain/usecases/medications/add_medication_use_case.dart';
import '../../../domain/usecases/medications/delete_medication_use_case.dart';
import '../../../domain/usecases/medications/update_medication_use_case.dart';
import '../../../domain/usecases/medications/watch_medications_use_case.dart';

part 'medication_event.dart';
part 'medication_state.dart';

class MedicationBloc extends Bloc<MedicationEvent, MedicationState> {
  MedicationBloc({
    required WatchMedicationsUseCase watchMedications,
    required AddMedicationUseCase addMedication,
    required UpdateMedicationUseCase updateMedication,
    required DeleteMedicationUseCase deleteMedication,
  })  : _watch = watchMedications,
        _add = addMedication,
        _update = updateMedication,
        _delete = deleteMedication,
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
      await _add(event.medication);
      emit(const MedicationActionSuccess('İlaç başarıyla eklendi.'));
    } on MedicationFailure catch (e) {
      emit(MedicationError(e.message));
    } catch (e) {
      emit(MedicationError(e.toString()));
    }
  }

  Future<void> _onUpdated(
      MedicationUpdated event, Emitter<MedicationState> emit) async {
    try {
      await _update(event.medication);
      emit(const MedicationActionSuccess('İlaç güncellendi.'));
    } on MedicationFailure catch (e) {
      emit(MedicationError(e.message));
    } catch (e) {
      emit(MedicationError(e.toString()));
    }
  }

  Future<void> _onDeleted(
      MedicationDeleted event, Emitter<MedicationState> emit) async {
    try {
      await _delete(event.medicationId);
      emit(const MedicationActionSuccess('İlaç silindi.'));
    } on MedicationFailure catch (e) {
      emit(MedicationError(e.message));
    } catch (e) {
      emit(MedicationError(e.toString()));
    }
  }
}