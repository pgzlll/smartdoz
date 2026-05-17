import 'package:dartz/dartz.dart';

import '../../entities/drug_interaction.dart';
import '../../repositories/interaction_repository.dart';

/// Koşul 1: Yeni ilaç eklendiğinde mevcut ilaçlarla etkileşim kontrolü.
/// Cache-first: Firestore'da kayıt varsa AI çağrısı yapmaz.
class CheckDrugInteractionUseCase {
  const CheckDrugInteractionUseCase(this._repository);

  final InteractionRepository _repository;

  Future<Either<InteractionFailure, DrugInteraction>> call({
    required String uid,
    required String newMedId,
    required String newMedName,
    required List<String> existingMedIds,
    required List<String> existingMedNames,
  }) async {
    if (existingMedIds.isEmpty) {
      return Right(
        DrugInteraction(
          id: 'no_existing_meds',
          uid: uid,
          medIds: [newMedId],
          warningLevel: InteractionWarningLevel.none,
          provider: 'rule_based',
          aiMessage:
              'Mevcut ilaç bulunmadığından etkileşim kontrolü yapılmadı.\n\n'
              '⚠️ Bu bilgi yalnızca genel bilgi amaçlıdır ve tıbbi tavsiye '
              'niteliği taşımaz. Lütfen doktorunuza veya eczacınıza danışın.',
          createdAt: DateTime.now(),
        ),
      );
    }

    try {
      final allIds = [newMedId, ...existingMedIds]..sort();
      final cached = await _repository.getCachedInteraction(allIds);
      if (cached != null) return Right(cached);

      final result = await _repository.checkInteraction(
        uid: uid,
        newMedId: newMedId,
        newMedName: newMedName,
        existingMedIds: existingMedIds,
        existingMedNames: existingMedNames,
      );
      return Right(result);
    } on InteractionFailure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(InteractionUnknownFailure(e.toString()));
    }
  }
}
