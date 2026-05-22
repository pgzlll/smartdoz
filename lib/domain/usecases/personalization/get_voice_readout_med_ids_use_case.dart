import '../../repositories/personalization_repository.dart';

class GetVoiceReadoutMedIdsUseCase {
  const GetVoiceReadoutMedIdsUseCase(this._repository);

  final PersonalizationRepository _repository;

  Future<Set<String>> call(String uid) =>
      _repository.getAppliedVoiceReadoutMedIds(uid);
}
