import '../entities/ocr_result.dart';

/// CLAUDE.md Rule 1: OCR output NEVER creates a medication record directly.
/// Bu repository sadece OCR iş ve sonuç belgelerini yönetir.
/// Medication oluşturma işlemi yalnızca ConfirmOcrResultUseCase üzerinden yapılır.
abstract class OcrRepository {
  /// Firestore'da ocrJobs belgesi oluşturur ve Cloud Storage'a resim yükler.
  /// Cloud Function (processOcrJob) bu belgeyi izler.
  Future<OcrJob> submitJob({
    required String uid,
    required String localImagePath,
  });

  /// Belirli bir jobId'ye ait ocrResults belgesini gerçek zamanlı dinler.
  /// Belge Cloud Function tarafından yazılır; status: pending_user_confirmation
  Stream<OcrResult?> watchResult(String jobId);

  /// Belirli bir resultId'ye ait ocrResult belgesini tek seferlik getirir.
  Future<OcrResult?> getResult(String resultId);
}
