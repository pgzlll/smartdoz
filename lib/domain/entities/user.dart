import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

/// SmartDoz kullanıcı profili.
///
/// Bu entity saf Dart'tır — hiçbir Flutter veya Firebase importu yoktur.
/// Firestore'dan okuma/yazma işlemleri DATA katmanındaki [UserModel] üzerinden yapılır.
@freezed
class AppUser with _$AppUser {
  const factory AppUser({
    required String uid,
    required String email,
    required String displayName,
    required NotificationPrefs notificationPrefs,
    CaregiverContact? caregiverContact,
    required DateTime createdAt,
  }) = _AppUser;
}

/// Kullanıcının bildirim tercihleri.
@freezed
class NotificationPrefs with _$NotificationPrefs {
  const factory NotificationPrefs({
    @Default(true) bool localEnabled,
    @Default(true) bool fcmEnabled,
    @Default(10) int defaultSnoozeMinutes,
    @Default('tr') String language,

    /// TTS konuşma hızı: 0.5 (yavaş) — 2.0 (hızlı). Varsayılan: 1.0
    @Default(1.0) double speechRate,

    /// Phase 6: Grace süresi sonunda MISSED kontrolü çalışsın mı?
    @Default(true) bool missedCheckEnabled,

    /// Phase 6: MISSED olduğunda bakıcıya escalationEvents yazılsın mı?
    @Default(true) bool notifyCaregiverOnMissed,

    /// Phase 6: MISSED kontrolü gecikmesi (dakika) — 15, 30 veya 60.
    @Default(30) int missedGraceMinutes,
  }) = _NotificationPrefs;
}

/// Bakıcı (caregiver) iletişim bilgileri.
/// Yalnızca [consentGiven] == true olduğunda escalation bildirimi gönderilir.
@freezed
class CaregiverContact with _$CaregiverContact {
  const factory CaregiverContact({
    required String name,
    String? phone,
    String? email,

    /// CLAUDE.md Kural 7: Bu alan false iken hiçbir bakıcı bildirimi gönderilemez.
    @Default(false) bool consentGiven,

    /// Bakıcının Firebase Auth UID — escalationEvents sorgusu için zorunlu.
    String? linkedCaregiverUid,

    /// İleride hibrit FCM için (Spark relay listener yeterli).
    String? fcmToken,
  }) = _CaregiverContact;
}