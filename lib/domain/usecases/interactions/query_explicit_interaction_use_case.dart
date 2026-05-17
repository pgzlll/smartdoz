import 'package:dartz/dartz.dart';

import '../../entities/drug_interaction.dart';
import '../../repositories/interaction_repository.dart';

/// Koşul 3: Kullanıcı "Birlikte alınabilir mi?" butonuna bastığında
/// iki ilaç arasında açık sorgu yapar.
/// Cache-first akışla çalışır.
class QueryExplicitInteractionUseCase {
  const QueryExplicitInteractionUseCase(this._repository);

  final InteractionRepository _repository;

  Future<Either<InteractionFailure, DrugInteraction>> call({
    required String uid,
    required String medIdA,
    required String medNameA,
    required String medIdB,
    required String medNameB,
  }) async {
    try {
      final sortedIds = [medIdA, medIdB]..sort();
      final cached = await _repository.getCachedInteraction(sortedIds);
      if (cached != null) return Right(cached);

      final result = await _repository.checkInteraction(
        uid: uid,
        newMedId: medIdA,
        newMedName: medNameA,
        existingMedIds: [medIdB],
        existingMedNames: [medNameB],
      );
      return Right(result);
    } on InteractionFailure catch (f) {
      return Left(f);
    } catch (e) {
      return Left(InteractionUnknownFailure(e.toString()));
    }
  }
}
