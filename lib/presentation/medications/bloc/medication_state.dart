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
  const MedicationLoaded(
    this.medications, {
    this.successMessage,
    this.errorMessage,
  });

  final List<Medication> medications;

  /// Tek seferlik snackbar metni; UI gösterdikten sonra temizlenir.
  final String? successMessage;

  /// İşlem hatası; liste korunur, UI gösterdikten sonra temizlenir.
  final String? errorMessage;
}

final class MedicationError extends MedicationState {
  const MedicationError(this.message);
  final String message;
}
