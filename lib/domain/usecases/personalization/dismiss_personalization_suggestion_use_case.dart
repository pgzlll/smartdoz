import '../../entities/personalization_params.dart';
import '../../repositories/personalization_repository.dart';

class DismissPersonalizationSuggestionUseCase {
  const DismissPersonalizationSuggestionUseCase(this._repository);

  final PersonalizationRepository _repository;

  Future<void> call({
    required String uid,
    required String medId,
    required PersonalizationSuggestionKind kind,
  }) =>
      _repository.dismissSuggestion(uid: uid, medId: medId, kind: kind);
}
