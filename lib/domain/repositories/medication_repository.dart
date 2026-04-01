import '../entities/medication.dart';

abstract interface class MedicationRepository {
  /// Kullanıcının tüm ilaçlarını gerçek zamanlı dinler.
  Stream<List<Medication>> watchMedications(String uid);

  /// Tek ilaç getirir.
  Future<Medication?> getMedication(String medicationId);

  /// Yeni ilaç ekler. Firestore'da medications/ + schedules/ birlikte oluşur.
  Future<Medication> addMedication(Medication medication);

  /// İlaç günceller.
  Future<Medication> updateMedication(Medication medication);

  /// İlaç siler (schedules/ dokümanı da silinir).
  Future<void> deleteMedication(String medicationId);

  /// Stok miktarını günceller (TAKEN event sonrası).
  /// [current] asla 0'ın altına inmez.
  Future<void> updateStock({
    required String medicationId,
    required int newCurrent,
  });
}

/// Medication işlemlerinde fırlatılabilecek hatalar.
sealed class MedicationFailure implements Exception {
  const MedicationFailure(this.message);
  final String message;
}

final class MedicationNotFoundFailure extends MedicationFailure {
  const MedicationNotFoundFailure() : super('İlaç bulunamadı.');
}

final class MedicationPermissionFailure extends MedicationFailure {
  const MedicationPermissionFailure() : super('Bu ilaca erişim yetkiniz yok.');
}

final class MedicationNetworkFailure extends MedicationFailure {
  const MedicationNetworkFailure() : super('Bağlantı hatası. Lütfen tekrar deneyin.');
}

final class UnknownMedicationFailure extends MedicationFailure {
  const UnknownMedicationFailure(super.message);
}