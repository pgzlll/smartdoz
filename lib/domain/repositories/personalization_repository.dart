import '../entities/medication_behavior_stats.dart';
import '../entities/personalization_params.dart';

abstract interface class PersonalizationRepository {
  Stream<PersonalizationParams?> watchParams(String uid);

  Future<PersonalizationParams?> getParams(String uid);

  Future<void> upsertSuggestions({
    required PersonalizationParams params,
  });

  Future<void> applyTimeShift({
    required String uid,
    required String medId,
    required int shiftMinutes,
  });

  Future<void> applySecondaryReminder({
    required String uid,
    required String medId,
  });

  Future<void> applyVoiceReadout({
    required String uid,
    required String medId,
  });

  Future<void> dismissSuggestion({
    required String uid,
    required String medId,
    required PersonalizationSuggestionKind kind,
  });

  Future<List<MedicationBehaviorStats>> getMedicationBehaviorStats({
    required String uid,
    required DateTime from,
    required DateTime to,
  });

  /// Son N reminder'ın ardışık MISSED sayısı (en yeniden geriye).
  Future<int> countTrailingMissedReminders({
    required String uid,
    int limit = 20,
  });

  /// Onaylanmış sesli okuma ilaç kimlikleri (Module 5 tüketimi).
  Future<Set<String>> getAppliedVoiceReadoutMedIds(String uid);

  Stream<Set<String>> watchAppliedVoiceReadoutMedIds(String uid);
}

sealed class PersonalizationFailure implements Exception {
  const PersonalizationFailure(this.message);
  final String message;
}

final class UnknownPersonalizationFailure extends PersonalizationFailure {
  const UnknownPersonalizationFailure(super.message);
}
