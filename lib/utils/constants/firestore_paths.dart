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
  static const String fcmTokens = 'fcm_tokens';

  /// Kullanıcı belgesi yolu: `users/{uid}`
  static String userDoc(String uid) => '$users/$uid';

  /// OCR görüntü depolama yolu: `users/{uid}/ocr/{jobId}.jpg`
  static String ocrImagePath(String uid, String jobId) =>
      '$users/$uid/ocr/$jobId.jpg';
}
