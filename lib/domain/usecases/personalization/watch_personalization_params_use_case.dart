import '../../entities/personalization_params.dart';
import '../../repositories/personalization_repository.dart';

class WatchPersonalizationParamsUseCase {
  const WatchPersonalizationParamsUseCase(this._repository);

  final PersonalizationRepository _repository;

  Stream<PersonalizationParams?> call(String uid) => _repository.watchParams(uid);
}
