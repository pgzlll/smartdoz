import '../../repositories/medication_repository.dart';

class DeleteMedicationUseCase {
  DeleteMedicationUseCase(this._repository);
  final MedicationRepository _repository;

  Future<void> call(String medicationId) =>
      _repository.deleteMedication(medicationId);
}