import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';
import '../../models/ai_summary_model.dart';
import '../../models/drug_interaction_model.dart';

/// Firestore `interactions/` ve `ai_summaries/` koleksiyonları için
/// cache okuma/yazma işlemleri.
class FirestoreInteractionDatasource {
  const FirestoreInteractionDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  /// Sıralanmış medId listesine göre önbellekte etkileşim arar.
  /// Döküman ID'si medId'lerin sıralı birleşiminden oluşur.
  Future<DrugInteractionModel?> getCachedInteraction(
      List<String> sortedMedIds) async {
    try {
      final docId = sortedMedIds.join('_');
      final snap = await _firestore
          .collection(FirestorePaths.interactions)
          .doc(docId)
          .get();
      if (!snap.exists || snap.data() == null) return null;
      return DrugInteractionModel.fromJson(snap.data()!, snap.id);
    } catch (_) {
      // Eski uid'siz doküman permission-denied verebilir — cache miss say
      return null;
    }
  }

  /// Etkileşim sonucunu Firestore'a yazar (önbellekleme).
  Future<void> saveInteraction(DrugInteractionModel model) async {
    try {
      final docId = (model.medIds..sort()).join('_');
      await _firestore
          .collection(FirestorePaths.interactions)
          .doc(docId)
          .set(model.toJson());
    } catch (_) {
      // Önbellekleme başarısız olsa da kullanıcıya sonuç gösterilir
    }
  }

  /// Belirli bir ilaç ID'si için özet önbelleğini alır.
  Future<AiSummaryModel?> getCachedSummary(String medId) async {
    try {
      final snap = await _firestore
          .collection(FirestorePaths.aiSummaries)
          .doc(medId)
          .get();
      if (!snap.exists || snap.data() == null) return null;
      return AiSummaryModel.fromJson(snap.data()!, snap.id);
    } catch (_) {
      // Eski uid'siz doküman permission-denied verebilir — cache miss say
      return null;
    }
  }

  /// AI özetini Firestore'a yazar (önbellekleme).
  Future<void> saveSummary(AiSummaryModel model) async {
    try {
      await _firestore
          .collection(FirestorePaths.aiSummaries)
          .doc(model.medId)
          .set(model.toJson());
    } catch (_) {
      // Önbellekleme başarısız olsa da kullanıcıya sonuç gösterilir
    }
  }

  /// Kullanıcının ilaç kümesiyle ilişkili etkileşimleri dinler.
  Stream<List<DrugInteractionModel>> watchInteractions(
      String uid, List<String> userMedIds) {
    if (userMedIds.isEmpty) return const Stream.empty();
    return _firestore
        .collection(FirestorePaths.interactions)
        .where('uid', isEqualTo: uid)
        .where('medIds', arrayContainsAny: userMedIds)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => DrugInteractionModel.fromJson(d.data(), d.id))
            .toList());
  }
}
