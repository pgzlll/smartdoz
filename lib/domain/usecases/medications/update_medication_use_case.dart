import '../../entities/medication.dart';
import '../../repositories/medication_repository.dart';

class UpdateMedicationUseCase {
  UpdateMedicationUseCase(this._repository);
  final MedicationRepository _repository;

  Future<Medication> call(Medication medication) =>
      _repository.updateMedication(medication);
}