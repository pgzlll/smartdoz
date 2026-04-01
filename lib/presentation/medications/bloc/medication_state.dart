part of 'medication_bloc.dart';

sealed class MedicationState {
  const MedicationState();
}

final class MedicationInitial extends MedicationState {
  const MedicationInitial();
}

final class MedicationLoading extends MedicationState {
  const MedicationLoading();
}

final class MedicationLoaded extends MedicationState {
  const MedicationLoaded(this.medications);
  final List<Medication> medications;
}

final class MedicationError extends MedicationState {
  const MedicationError(this.message);
  final String message;
}

final class MedicationActionSuccess extends MedicationState {
  const MedicationActionSuccess(this.message);
  final String message;
}