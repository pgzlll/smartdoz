import '../../domain/entities/user.dart';
import '../../domain/usecases/personalization/evaluate_pattern_escalations_use_case.dart';
import '../../domain/usecases/personalization/evaluate_personalization_suggestions_use_case.dart';

/// Oturum açılışında ve uygulama ön plana gelince Phase 9 değerlendirmesi.
class Phase9Coordinator {
  Phase9Coordinator({
    required EvaluatePersonalizationSuggestionsUseCase evaluateSuggestions,
    required EvaluatePatternEscalationsUseCase evaluateEscalations,
  })  : _evaluateSuggestions = evaluateSuggestions,
        _evaluateEscalations = evaluateEscalations;

  final EvaluatePersonalizationSuggestionsUseCase _evaluateSuggestions;
  final EvaluatePatternEscalationsUseCase _evaluateEscalations;

  Future<void> onUserAuthenticated(AppUser user) async {
    await runEvaluation(uid: user.uid);
  }

  Future<void> runEvaluation({required String uid}) async {
    try {
      await _evaluateSuggestions(uid: uid);
      await _evaluateEscalations();
    } catch (_) {
      // Kişiselleştirme arka plan işi — UI'ı bloklamaz.
    }
  }
}
