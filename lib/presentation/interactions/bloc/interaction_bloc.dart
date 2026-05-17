import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/interaction_repository.dart';
import '../../../domain/usecases/interactions/check_drug_interaction_use_case.dart';
import '../../../domain/usecases/interactions/detect_conflicts_use_case.dart';
import '../../../domain/usecases/interactions/query_explicit_interaction_use_case.dart';
import 'interaction_event.dart';
import 'interaction_state.dart';

class InteractionBloc extends Bloc<InteractionEvent, InteractionState> {
  InteractionBloc({
    required CheckDrugInteractionUseCase checkInteraction,
    required QueryExplicitInteractionUseCase queryExplicit,
    required InteractionRepository repository,
  })  : _checkInteraction = checkInteraction,
        _queryExplicit = queryExplicit,
        _repository = repository,
        super(const InteractionInitial()) {
    on<NewMedicationInteractionRequested>(_onNewMedicationInteraction);
    on<ConflictInteractionRequested>(_onConflictInteraction);
    on<ExplicitInteractionQueried>(_onExplicitQuery);
    on<ConflictDetectionRequested>(_onConflictDetection);
    on<InteractionReset>((_, emit) => emit(const InteractionInitial()));
  }

  final CheckDrugInteractionUseCase _checkInteraction;
  final QueryExplicitInteractionUseCase _queryExplicit;
  final InteractionRepository _repository;

  final _detectConflicts = const DetectConflictsUseCase();

  /// Koşul 1 — yeni ilaç eklendikten sonra
  Future<void> _onNewMedicationInteraction(
    NewMedicationInteractionRequested event,
    Emitter<InteractionState> emit,
  ) async {
    emit(const InteractionLoading());
    final result = await _checkInteraction(
      uid: event.uid,
      newMedId: event.newMedication.id,
      newMedName: event.newMedication.name,
      existingMedIds: event.existingMedications.map((m) => m.id).toList(),
      existingMedNames: event.existingMedications.map((m) => m.name).toList(),
    );
    result.fold(
      (failure) => emit(InteractionError(message: failure.message)),
      (interaction) => emit(InteractionResultLoaded(interaction: interaction)),
    );
  }

  /// Koşul 2 — çakışma zaten tespit edildi, AI bilgisi iste
  Future<void> _onConflictInteraction(
    ConflictInteractionRequested event,
    Emitter<InteractionState> emit,
  ) async {
    emit(const InteractionLoading());
    try {
      final allIds = [event.medIdA, event.medIdB]..sort();
      final cached = await _repository.getCachedInteraction(allIds);
      if (cached != null) {
        emit(InteractionResultLoaded(interaction: cached));
        return;
      }
      final result = await _repository.checkConflictInteraction(
        uid: event.uid,
        medIdA: event.medIdA,
        medNameA: event.medNameA,
        medIdB: event.medIdB,
        medNameB: event.medNameB,
        timeDiffMinutes: event.timeDiffMinutes,
      );
      emit(InteractionResultLoaded(interaction: result));
    } on InteractionFailure catch (f) {
      emit(InteractionError(message: f.message));
    } catch (_) {
      emit(const InteractionError(message: 'Beklenmeyen hata oluştu.'));
    }
  }

  /// Koşul 3 — kullanıcı açık sorgu yaptı
  Future<void> _onExplicitQuery(
    ExplicitInteractionQueried event,
    Emitter<InteractionState> emit,
  ) async {
    emit(const InteractionLoading());
    final result = await _queryExplicit(
      uid: event.uid,
      medIdA: event.medA.id,
      medNameA: event.medA.name,
      medIdB: event.medB.id,
      medNameB: event.medB.name,
    );
    result.fold(
      (failure) => emit(InteractionError(message: failure.message)),
      (interaction) => emit(InteractionResultLoaded(interaction: interaction)),
    );
  }

  /// Client-side çakışma taraması
  void _onConflictDetection(
    ConflictDetectionRequested event,
    Emitter<InteractionState> emit,
  ) {
    final conflicts = _detectConflicts(event.reminders);
    if (conflicts.isEmpty) {
      emit(const NoConflictsFound());
    } else {
      emit(ConflictsDetected(conflicts: conflicts));
    }
  }
}
