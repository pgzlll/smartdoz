import '../../repositories/personalization_repository.dart';

/// Onaylanmış sesli okuma ilaçlarını izler (Phase 9 → Phase 8 tüketimi).
class WatchVoiceReadoutMedIdsUseCase {
  const WatchVoiceReadoutMedIdsUseCase(this._repository);

  final PersonalizationRepository _repository;

  Stream<Set<String>> call(String uid) =>
      _repository.watchAppliedVoiceReadoutMedIds(uid);
}
