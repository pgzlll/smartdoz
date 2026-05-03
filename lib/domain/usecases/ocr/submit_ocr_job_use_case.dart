import '../../entities/ocr_result.dart';
import '../../repositories/ocr_repository.dart';

/// OCR işi başlatır: resmi Cloud Storage'a yükler, ocrJobs belgesi oluşturur.
/// Cloud Function (processOcrJob) bu belgeyi izleyerek OCR işlemini başlatır.
class SubmitOcrJobUseCase {
  const SubmitOcrJobUseCase(this._repository);
  final OcrRepository _repository;

  Future<OcrJob> call({
    required String uid,
    required String localImagePath,
  }) {
    return _repository.submitJob(uid: uid, localImagePath: localImagePath);
  }
}
