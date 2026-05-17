import '../../domain/entities/ai_summary.dart';
import '../../domain/entities/drug_interaction.dart';
import '../../domain/repositories/interaction_repository.dart';
import '../datasources/remote/firestore_interaction_datasource.dart';
import '../datasources/remote/groq_ai_datasource.dart';

/// [InteractionRepository] implementasyonu.
/// Cache-first strateji: önce Firestore önbelleğini kontrol eder,
/// yoksa Cloud Function üzerinden Gemini Flash'ı çağırır.
class InteractionRepositoryImpl implements InteractionRepository {
  const InteractionRepositoryImpl({
    required FirestoreInteractionDatasource firestoreDatasource,
    required GroqAiDatasource geminiDatasource,
  })  : _firestore = firestoreDatasource,
        _gemini = geminiDatasource;

  final FirestoreInteractionDatasource _firestore;
  final GroqAiDatasource _gemini;

  @override
  Future<DrugInteraction?> getCachedInteraction(List<String> medIds) async {
    final sorted = [...medIds]..sort();
    final model = await _firestore.getCachedInteraction(sorted);
    return model?.toEntity();
  }

  @override
  Future<DrugInteraction> checkInteraction({
    required String uid,
    required String newMedId,
    required String newMedName,
    required List<String> existingMedIds,
    required List<String> existingMedNames,
  }) async {
    final model = await _gemini.checkInteraction(
      uid: uid,
      newMedId: newMedId,
      newMedName: newMedName,
      existingMedIds: existingMedIds,
      existingMedNames: existingMedNames,
    );
    // Sonucu önbelleğe yaz
    await _firestore.saveInteraction(model);
    return model.toEntity();
  }

  @override
  Future<DrugInteraction> checkConflictInteraction({
    required String uid,
    required String medIdA,
    required String medNameA,
    required String medIdB,
    required String medNameB,
    required int timeDiffMinutes,
  }) async {
    final model = await _gemini.checkConflictInteraction(
      uid: uid,
      medIdA: medIdA,
      medNameA: medNameA,
      medIdB: medIdB,
      medNameB: medNameB,
      timeDiffMinutes: timeDiffMinutes,
    );
    await _firestore.saveInteraction(model);
    return model.toEntity();
  }

  @override
  Stream<List<DrugInteraction>> watchUserInteractions(
      String uid, List<String> userMedIds) {
    return _firestore
        .watchInteractions(uid, userMedIds)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<AiSummary?> getCachedSummary(String medId) async {
    final model = await _firestore.getCachedSummary(medId);
    return model?.toEntity();
  }

  @override
  Future<AiSummary> generateSummary({
    required String medId,
    required String uid,
    required String medName,
    required String dosage,
    required String frequency,
  }) async {
    final model = await _gemini.generateSummary(
      medId: medId,
      uid: uid,
      medName: medName,
      dosage: dosage,
      frequency: frequency,
    );
    await _firestore.saveSummary(model);
    return model.toEntity();
  }

  @override
  Future<AiSummary> summarizeProspectusText({
    required String medId,
    required String uid,
    required String medName,
    required String rawText,
  }) async {
    final model = await _gemini.summarizeProspectusText(
      medId: medId,
      uid: uid,
      medName: medName,
      rawText: rawText,
    );
    // Prospektüs özetini önbelleğe yaz (mevcut özeti üzerine yazar)
    await _firestore.saveSummary(model);
    return model.toEntity();
  }
}
