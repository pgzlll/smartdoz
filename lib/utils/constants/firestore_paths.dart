/// Tüm Firestore koleksiyon ve doküman yolları.
/// Magic string kullanımını önler; refactor tek yerden yapılır.
abstract final class FirestorePaths {
  static const String users = 'users';
  static const String medications = 'medications';
  static const String schedules = 'schedules';
  static const String reminders = 'reminders';
  static const String doseEvents = 'doseEvents';
  static const String ocrJobs = 'ocrJobs';
  static const String ocrResults = 'ocrResults';
  static const String analyticsDaily = 'analyticsDaily';
  static const String personalizationParams = 'personalizationParams';
  static const String escalationEvents = 'escalationEvents';
  static const String caregiverLinks = 'caregiverLinks';
  static const String fcmTokens = 'fcm_tokens';

  // Phase 5 — AI / Interaction
  static const String interactions = 'interactions';
  static const String aiSummaries = 'ai_summaries';

  /// Kullanıcı belgesi yolu: `users/{uid}`
  static String userDoc(String uid) => '$users/$uid';

  /// OCR görüntü depolama yolu: `users/{uid}/ocr/{jobId}.jpg`
  static String ocrImagePath(String uid, String jobId) =>
      '$users/$uid/ocr/$jobId.jpg';

  /// İlaç etkileşimi önbellek yolu: `interactions/{interactionId}`
  static String interactionDoc(String interactionId) =>
      '$interactions/$interactionId';

  /// AI özet önbellek yolu: `ai_summaries/{medId}`
  static String aiSummaryDoc(String medId) => '$aiSummaries/$medId';
}
