import 'package:equatable/equatable.dart';

import '../../../domain/entities/ai_summary.dart';

abstract class AiSummaryState extends Equatable {
  const AiSummaryState();

  @override
  List<Object?> get props => [];
}

final class AiSummaryInitial extends AiSummaryState {
  const AiSummaryInitial();
}

final class AiSummaryLoading extends AiSummaryState {
  const AiSummaryLoading();
}

/// Prospektüs OCR taraması yapılıyor (kamera + ML Kit).
final class ProspectusScanning extends AiSummaryState {
  const ProspectusScanning();
}

final class AiSummaryLoaded extends AiSummaryState {
  const AiSummaryLoaded({required this.summary});

  final AiSummary summary;

  @override
  List<Object?> get props => [summary];
}

final class AiSummaryError extends AiSummaryState {
  const AiSummaryError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
