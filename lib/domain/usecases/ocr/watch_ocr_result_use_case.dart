import '../../entities/ocr_result.dart';
import '../../repositories/ocr_repository.dart';

/// Belirli bir OCR işinin sonucunu gerçek zamanlı izler.
/// Cloud Function ocrResults belgesini yazdığı anda stream güncellenir.
class WatchOcrResultUseCase {
  const WatchOcrResultUseCase(this._repository);
  final OcrRepository _repository;

  Stream<OcrResult?> call(String jobId) {
    return _repository.watchResult(jobId);
  }
}
