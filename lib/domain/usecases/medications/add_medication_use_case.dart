import '../../entities/medication.dart';
import '../../repositories/medication_repository.dart';

class AddMedicationUseCase {
  AddMedicationUseCase(this._repository);
  final MedicationRepository _repository;

  Future<Medication> call(Medication medication) {
    if (medication.name.trim().isEmpty) {
      throw const UnknownMedicationFailure('İlaç adı boş bırakılamaz.');
    }
    if (medication.dosage.trim().isEmpty) {
      throw const UnknownMedicationFailure('Doz bilgisi boş bırakılamaz.');
    }
    if (medication.usageTimes.isEmpty) {
      throw const UnknownMedicationFailure('En az bir kullanım saati girilmelidir.');
    }
    return _repository.addMedication(medication);
  }
}