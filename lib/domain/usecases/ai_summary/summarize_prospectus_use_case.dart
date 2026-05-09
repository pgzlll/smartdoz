import 'package:dartz/dartz.dart';

import '../../entities/ai_summary.dart';
import '../../entities/medication.dart';
import '../../repositories/interaction_repository.dart';

/// Kullanıcının kameradan taradığı prospektüs görselinden
/// ML Kit ile çıkarılan ham metni Gemini Flash'a göndererek özetler.
///
/// Hocanın istediği akış:
///   Kamera → ML Kit OCR → Ham Metin → Gemini → Anlaşılır Türkçe Özet
class SummarizeProspectusUseCase {
  const SummarizeProspectusUseCase(this._repository);

  final InteractionRepository _repository;

  Future<Either<InteractionFailure, AiSummary>> call({
    required Medication medication,
    required String uid,
    required String rawOcrText,
  }) async {
    if (rawOcrText.trim().isEmpty) {
      return const Left(
        InteractionUnknownFailure(
          'Prospektüs metni okunamadı. Lütfen daha net bir fotoğraf çekin.',
        ),
      );
    }

    try {
      final result = await _repository.summarizeProspectusText(
        medId: medication.id,
        uid: uid,
        medName: medication.name,
        rawText: rawOcrText,
      );
      return Right(result);
    } on InteractionFailure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(InteractionUnknownFailure(e.toString()));
    }
  }
}
