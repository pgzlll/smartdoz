import '../entities/drug_interaction.dart';
import '../entities/ai_summary.dart';

/// İlaç etkileşimi ve AI özet erişim sözleşmesi.
/// Implementasyon data/ katmanında; Gemini Flash Cloud Function üzerinden çağrılır.
abstract interface class InteractionRepository {
  /// Firestore önbelleğinden etkileşim kontrolü yapar.
  /// Belirtilen ilaç kümesi için kayıt varsa döner, yoksa null döner.
  Future<DrugInteraction?> getCachedInteraction(List<String> medIds);

  /// Yeni ilaç eklendiğinde (Koşul 1) veya açık kullanıcı sorgusunda (Koşul 3)
  /// Cloud Function üzerinden Gemini Flash'ı çağırır; cache-first akışla çalışır.
  Future<DrugInteraction> checkInteraction({
    required String uid,
    required String newMedId,
    required String newMedName,
    required List<String> existingMedIds,
    required List<String> existingMedNames,
  });

  /// Çakışma tespiti sonrasında (Koşul 2) iki ilaç için etkileşim bilgisi alır.
  Future<DrugInteraction> checkConflictInteraction({
    required String uid,
    required String medIdA,
    required String medNameA,
    required String medIdB,
    required String medNameB,
    required int timeDiffMinutes,
  });

  /// Kullanıcının tüm etkileşim geçmişini stream olarak döner.
  Stream<List<DrugInteraction>> watchUserInteractions(
      String uid, List<String> userMedIds);

  /// Firestore önbelleğinden AI özet alır; yoksa null döner.
  Future<AiSummary?> getCachedSummary(String medId);

  /// Cloud Function üzerinden Gemini Flash'ı çağırarak ilaç özetini oluşturur.
  Future<AiSummary> generateSummary({
    required String medId,
    required String uid,
    required String medName,
    required String dosage,
    required String frequency,
  });

  /// Kullanıcının OCR ile taradığı prospektüs ham metnini Gemini ile özetler.
  Future<AiSummary> summarizeProspectusText({
    required String medId,
    required String uid,
    required String medName,
    required String rawText,
  });
}

/// Etkileşim işlemlerinde fırlatılabilecek hatalar.
sealed class InteractionFailure implements Exception {
  const InteractionFailure(this.message);
  final String message;
}

final class InteractionNetworkFailure extends InteractionFailure {
  const InteractionNetworkFailure()
      : super('Bağlantı hatası. Lütfen tekrar deneyin.');
}

final class InteractionRateLimitFailure extends InteractionFailure {
  const InteractionRateLimitFailure()
      : super('İstek sınırına ulaşıldı. Lütfen biraz bekleyin.');
}

final class InteractionUnknownFailure extends InteractionFailure {
  const InteractionUnknownFailure(super.message);
}

final class ApiKeyMissingFailure extends InteractionFailure {
  const ApiKeyMissingFailure()
      : super(
          'Gemini API anahtarı tanımlı değil.\n\n'
          'Uygulamayı şu komutla çalıştırın:\n'
          'flutter run -d <cihaz> --dart-define=GROQ_API_KEY=gsk_...',
        );
}
