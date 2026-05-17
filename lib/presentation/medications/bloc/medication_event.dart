part of 'medication_bloc.dart';

sealed class MedicationEvent {
  const MedicationEvent();
}

final class MedicationWatchStarted extends MedicationEvent {
  const MedicationWatchStarted(this.uid);
  final String uid;
}

final class MedicationAdded extends MedicationEvent {
  const MedicationAdded(this.medication);
  final Medication medication;
}

final class MedicationUpdated extends MedicationEvent {
  const MedicationUpdated(this.medication);
  final Medication medication;
}

final class MedicationDeleted extends MedicationEvent {
  const MedicationDeleted({required this.medicationId, required this.uid});
  final String medicationId;
  final String uid;
}

final class MedicationSnackbarConsumed extends MedicationEvent {
  const MedicationSnackbarConsumed();
}