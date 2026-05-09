import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/ai_summary/get_medication_summary_use_case.dart';
import '../../../domain/usecases/ai_summary/summarize_prospectus_use_case.dart';
import 'ai_summary_event.dart';
import 'ai_summary_state.dart';

class AiSummaryBloc extends Bloc<AiSummaryEvent, AiSummaryState> {
  AiSummaryBloc({
    required GetMedicationSummaryUseCase getSummary,
    required SummarizeProspectusUseCase summarizeProspectus,
  })  : _getSummary = getSummary,
        _summarizeProspectus = summarizeProspectus,
        super(const AiSummaryInitial()) {
    on<SummaryRequested>(_onSummaryRequested);
    on<ProspectusOcrCompleted>(_onProspectusOcrCompleted);
    on<SummaryReset>((_, emit) => emit(const AiSummaryInitial()));
  }

  final GetMedicationSummaryUseCase _getSummary;
  final SummarizeProspectusUseCase _summarizeProspectus;

  Future<void> _onSummaryRequested(
    SummaryRequested event,
    Emitter<AiSummaryState> emit,
  ) async {
    emit(const AiSummaryLoading());
    final result = await _getSummary(
      medication: event.medication,
      uid: event.uid,
    );
    result.fold(
      (failure) => emit(AiSummaryError(message: failure.message)),
      (summary) => emit(AiSummaryLoaded(summary: summary)),
    );
  }

  /// Kullanıcının taradığı prospektüs metnini Gemini ile özetler.
  Future<void> _onProspectusOcrCompleted(
    ProspectusOcrCompleted event,
    Emitter<AiSummaryState> emit,
  ) async {
    emit(const AiSummaryLoading());
    final result = await _summarizeProspectus(
      medication: event.medication,
      uid: event.uid,
      rawOcrText: event.rawOcrText,
    );
    result.fold(
      (failure) => emit(AiSummaryError(message: failure.message)),
      (summary) => emit(AiSummaryLoaded(summary: summary)),
    );
  }
}
