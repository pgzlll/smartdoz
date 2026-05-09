import 'package:dartz/dartz.dart';

import '../../entities/ai_summary.dart';
import '../../entities/medication.dart';
import '../../repositories/interaction_repository.dart';

/// Koşul 1 türevi — kullanıcı ilacın prospektüs özetini görmek istediğinde çağrılır.
/// Cache-first: önbellekte varsa AI çağrısı yapmaz.
class GetMedicationSummaryUseCase {
  const GetMedicationSummaryUseCase(this._repository);

  final InteractionRepository _repository;

  Future<Either<InteractionFailure, AiSummary>> call({
    required Medication medication,
    required String uid,
  }) async {
    try {
      final cached = await _repository.getCachedSummary(medication.id);
      if (cached != null && !_isExpired(cached) && !_isErrorSummary(cached)) {
        return Right(cached);
      }

      final result = await _repository.generateSummary(
        medId: medication.id,
        uid: uid,
        medName: medication.name,
        dosage: medication.dosage,
        frequency: medication.frequency,
      );
      return Right(result);
    } on InteractionFailure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(InteractionUnknownFailure(e.toString()));
    }
  }

  bool _isExpired(AiSummary summary) {
    if (summary.expiresAt == null) return false;
    return DateTime.now().isAfter(summary.expiresAt!);
  }

  /// Firestore'a kaydedilmiş hata metni içeren bozuk önbellek kayıtlarını atla.
  bool _isErrorSummary(AiSummary summary) {
    final t = summary.summaryText;
    return t.contains('özetlenemiyor') ||
        t.contains('alınamadı') ||
        t.contains('özetlenemedi') ||
        t.trim().isEmpty;
  }
}
