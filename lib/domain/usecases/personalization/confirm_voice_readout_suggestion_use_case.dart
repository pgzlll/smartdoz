import '../../repositories/personalization_repository.dart';

/// Sesli okuma önerisini onaylar — sesli asistan bu ilaçları önceliklendirir.
class ConfirmVoiceReadoutSuggestionUseCase {
  const ConfirmVoiceReadoutSuggestionUseCase(this._repository);

  final PersonalizationRepository _repository;

  Future<void> call({
    required String uid,
    required String medId,
  }) =>
      _repository.applyVoiceReadout(uid: uid, medId: medId);
}
