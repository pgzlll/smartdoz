import '../../entities/medication.dart';
import '../../repositories/medication_repository.dart';

class WatchMedicationsUseCase {
  WatchMedicationsUseCase(this._repository);
  final MedicationRepository _repository;

  Stream<List<Medication>> call(String uid) =>
      _repository.watchMedications(uid);
}