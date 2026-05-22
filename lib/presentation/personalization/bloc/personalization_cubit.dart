import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/medication.dart';
import '../../../domain/entities/personalization_params.dart';
import '../../../domain/repositories/medication_repository.dart';
import '../../../domain/usecases/personalization/confirm_secondary_reminder_suggestion_use_case.dart';
import '../../../domain/usecases/personalization/confirm_time_shift_suggestion_use_case.dart';
import '../../../domain/usecases/personalization/confirm_voice_readout_suggestion_use_case.dart';
import '../../../domain/usecases/personalization/dismiss_personalization_suggestion_use_case.dart';
import '../../../domain/usecases/personalization/evaluate_personalization_suggestions_use_case.dart';
import '../../../domain/usecases/personalization/watch_personalization_params_use_case.dart';

sealed class PersonalizationState {
  const PersonalizationState();
}

class PersonalizationInitial extends PersonalizationState {
  const PersonalizationInitial();
}

class PersonalizationLoading extends PersonalizationState {
  const PersonalizationLoading();
}

class PersonalizationLoaded extends PersonalizationState {
  const PersonalizationLoaded({
    required this.params,
    required this.medications,
    this.actionInProgress,
  });

  final PersonalizationParams? params;
  final List<Medication> medications;
  final String? actionInProgress;

  List<String> get pendingMedIds =>
      params?.medicationsWithPendingSuggestions.toList() ?? const [];
}

class PersonalizationError extends PersonalizationState {
  const PersonalizationError(this.message);
  final String message;
}

class PersonalizationCubit extends Cubit<PersonalizationState> {
  PersonalizationCubit({
    required WatchPersonalizationParamsUseCase watchParams,
    required EvaluatePersonalizationSuggestionsUseCase evaluateSuggestions,
    required ConfirmTimeShiftSuggestionUseCase confirmTimeShift,
    required ConfirmSecondaryReminderSuggestionUseCase confirmSecondary,
    required ConfirmVoiceReadoutSuggestionUseCase confirmVoice,
    required DismissPersonalizationSuggestionUseCase dismiss,
    required MedicationRepository medicationRepository,
  })  : _watchParams = watchParams,
        _evaluateSuggestions = evaluateSuggestions,
        _confirmTimeShift = confirmTimeShift,
        _confirmSecondary = confirmSecondary,
        _confirmVoice = confirmVoice,
        _dismiss = dismiss,
        _medications = medicationRepository,
        super(const PersonalizationInitial());

  final WatchPersonalizationParamsUseCase _watchParams;
  final EvaluatePersonalizationSuggestionsUseCase _evaluateSuggestions;
  final ConfirmTimeShiftSuggestionUseCase _confirmTimeShift;
  final ConfirmSecondaryReminderSuggestionUseCase _confirmSecondary;
  final ConfirmVoiceReadoutSuggestionUseCase _confirmVoice;
  final DismissPersonalizationSuggestionUseCase _dismiss;
  final MedicationRepository _medications;

  StreamSubscription<PersonalizationParams?>? _paramsSub;
  StreamSubscription<List<Medication>>? _medsSub;
  String? _uid;
  PersonalizationParams? _latestParams;
  List<Medication> _latestMeds = [];

  Future<void> start(String uid) async {
    _uid = uid;
    emit(const PersonalizationLoading());
    await _paramsSub?.cancel();
    await _medsSub?.cancel();

    _medsSub = _medications.watchMedications(uid).listen(
      (meds) {
        _latestMeds = meds;
        _emitLoaded();
      },
      onError: (e) => emit(PersonalizationError(e.toString())),
    );

    _paramsSub = _watchParams(uid).listen(
      (params) {
        _latestParams = params;
        _emitLoaded();
      },
      onError: (e) => emit(PersonalizationError(e.toString())),
    );

    try {
      await _evaluateSuggestions(uid: uid);
    } catch (e) {
      emit(PersonalizationError(e.toString()));
    }
  }

  void _emitLoaded() {
    emit(
      PersonalizationLoaded(
        params: _latestParams,
        medications: _latestMeds,
      ),
    );
  }

  Future<void> confirmTimeShift(String medId) async {
    final uid = _uid;
    if (uid == null) return;
    emit(
      PersonalizationLoaded(
        params: _latestParams,
        medications: _latestMeds,
        actionInProgress: medId,
      ),
    );
    try {
      await _confirmTimeShift(uid: uid, medId: medId);
    } catch (e) {
      emit(PersonalizationError(e.toString()));
    }
  }

  Future<void> confirmSecondaryReminder(String medId) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _confirmSecondary(uid: uid, medId: medId);
    } catch (e) {
      emit(PersonalizationError(e.toString()));
    }
  }

  Future<void> confirmVoiceReadout(String medId) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _confirmVoice(uid: uid, medId: medId);
    } catch (e) {
      emit(PersonalizationError(e.toString()));
    }
  }

  Future<void> dismiss(
    String medId,
    PersonalizationSuggestionKind kind,
  ) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _dismiss(uid: uid, medId: medId, kind: kind);
    } catch (e) {
      emit(PersonalizationError(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _paramsSub?.cancel();
    await _medsSub?.cancel();
    return super.close();
  }
}
