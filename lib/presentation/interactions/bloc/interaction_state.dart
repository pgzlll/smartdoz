import 'package:equatable/equatable.dart';

import '../../../domain/entities/conflict_result.dart';
import '../../../domain/entities/drug_interaction.dart';

abstract class InteractionState extends Equatable {
  const InteractionState();

  @override
  List<Object?> get props => [];
}

/// Başlangıç durumu.
final class InteractionInitial extends InteractionState {
  const InteractionInitial();
}

/// AI etkileşim sorgusu sürüyor.
final class InteractionLoading extends InteractionState {
  const InteractionLoading();
}

/// Çakışma tespiti tamamlandı (AI çağrısı yapılmadan önce).
final class ConflictsDetected extends InteractionState {
  const ConflictsDetected({required this.conflicts});

  final List<ConflictResult> conflicts;

  @override
  List<Object?> get props => [conflicts];
}

/// AI etkileşim sonucu alındı.
final class InteractionResultLoaded extends InteractionState {
  const InteractionResultLoaded({required this.interaction});

  final DrugInteraction interaction;

  @override
  List<Object?> get props => [interaction];
}

/// Hata oluştu.
final class InteractionError extends InteractionState {
  const InteractionError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Çakışma yok, ilaçlar birbirinden bağımsız zaman dilimlerinde.
final class NoConflictsFound extends InteractionState {
  const NoConflictsFound();
}
