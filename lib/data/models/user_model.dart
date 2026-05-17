import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/user.dart';

/// Firestore ↔ AppUser dönüşümünü yöneten DTO.
///
/// - [fromFirestore]: Firestore dokümanı → UserModel
/// - [toFirestore]:   UserModel → Firestore'a yazılacak Map
/// - [toEntity]:      UserModel → saf domain entity (AppUser)
/// - [fromEntity]:    AppUser   → UserModel (güncelleme senaryosu)
class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.notificationPrefs,
    this.caregiverContact,
    required this.createdAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final NotificationPrefsModel notificationPrefs;
  final CaregiverContactModel? caregiverContact;
  final DateTime createdAt;

  // ── Firestore → Model ──────────────────────────────────────────────────────

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserModel(
      uid: doc.id,
      email: data['email'] as String,
      displayName: data['displayName'] as String,
      notificationPrefs: NotificationPrefsModel.fromMap(
        data['notificationPrefs'] as Map<String, dynamic>? ?? {},
      ),
      caregiverContact: data['caregiverContact'] != null
          ? CaregiverContactModel.fromMap(
              data['caregiverContact'] as Map<String, dynamic>,
            )
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // ── Model → Firestore ──────────────────────────────────────────────────────

  Map<String, dynamic> toFirestore() => {
        'email': email,
        'displayName': displayName,
        'notificationPrefs': notificationPrefs.toMap(),
        'caregiverContact': caregiverContact?.toMap(),
        'createdAt': Timestamp.fromDate(createdAt),
      };

  // ── Model → Domain Entity ──────────────────────────────────────────────────

  AppUser toEntity() => AppUser(
        uid: uid,
        email: email,
        displayName: displayName,
        notificationPrefs: notificationPrefs.toEntity(),
        caregiverContact: caregiverContact?.toEntity(),
        createdAt: createdAt,
      );

  // ── Domain Entity → Model ──────────────────────────────────────────────────

  factory UserModel.fromEntity(AppUser user) => UserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        notificationPrefs:
            NotificationPrefsModel.fromEntity(user.notificationPrefs),
        caregiverContact: user.caregiverContact != null
            ? CaregiverContactModel.fromEntity(user.caregiverContact!)
            : null,
        createdAt: user.createdAt,
      );
}

// ── Alt Modeller ───────────────────────────────────────────────────────────────

class NotificationPrefsModel {
  const NotificationPrefsModel({
    required this.localEnabled,
    required this.fcmEnabled,
    required this.defaultSnoozeMinutes,
    required this.language,
    required this.speechRate,
    required this.missedCheckEnabled,
    required this.notifyCaregiverOnMissed,
    required this.missedGraceMinutes,
  });

  final bool localEnabled;
  final bool fcmEnabled;
  final int defaultSnoozeMinutes;
  final String language;
  final double speechRate;
  final bool missedCheckEnabled;
  final bool notifyCaregiverOnMissed;
  final int missedGraceMinutes;

  factory NotificationPrefsModel.fromMap(Map<String, dynamic> map) =>
      NotificationPrefsModel(
        localEnabled: map['localEnabled'] as bool? ?? true,
        fcmEnabled: map['fcmEnabled'] as bool? ?? true,
        defaultSnoozeMinutes: (map['defaultSnoozeMinutes'] as int?) ??
            (map['defaultSnoozeMins'] as int?) ??
            10,
        language: map['language'] as String? ?? 'tr',
        speechRate: (map['speechRate'] as num?)?.toDouble() ?? 1.0,
        missedCheckEnabled: map['missedCheckEnabled'] as bool? ?? true,
        notifyCaregiverOnMissed:
            map['notifyCaregiverOnMissed'] as bool? ?? true,
        missedGraceMinutes: map['missedGraceMinutes'] as int? ?? 30,
      );

  Map<String, dynamic> toMap() => {
        'localEnabled': localEnabled,
        'fcmEnabled': fcmEnabled,
        'defaultSnoozeMinutes': defaultSnoozeMinutes,
        'language': language,
        'speechRate': speechRate,
        'missedCheckEnabled': missedCheckEnabled,
        'notifyCaregiverOnMissed': notifyCaregiverOnMissed,
        'missedGraceMinutes': missedGraceMinutes,
      };

  NotificationPrefs toEntity() => NotificationPrefs(
        localEnabled: localEnabled,
        fcmEnabled: fcmEnabled,
        defaultSnoozeMinutes: defaultSnoozeMinutes,
        language: language,
        speechRate: speechRate,
        missedCheckEnabled: missedCheckEnabled,
        notifyCaregiverOnMissed: notifyCaregiverOnMissed,
        missedGraceMinutes: missedGraceMinutes,
      );

  factory NotificationPrefsModel.fromEntity(NotificationPrefs e) =>
      NotificationPrefsModel(
        localEnabled: e.localEnabled,
        fcmEnabled: e.fcmEnabled,
        defaultSnoozeMinutes: e.defaultSnoozeMinutes,
        language: e.language,
        speechRate: e.speechRate,
        missedCheckEnabled: e.missedCheckEnabled,
        notifyCaregiverOnMissed: e.notifyCaregiverOnMissed,
        missedGraceMinutes: e.missedGraceMinutes,
      );
}

class CaregiverContactModel {
  const CaregiverContactModel({
    required this.name,
    this.phone,
    this.email,
    required this.consentGiven,
    this.linkedCaregiverUid,
    this.fcmToken,
  });

  final String name;
  final String? phone;
  final String? email;
  final bool consentGiven;
  final String? linkedCaregiverUid;
  final String? fcmToken;

  factory CaregiverContactModel.fromMap(Map<String, dynamic> map) =>
      CaregiverContactModel(
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String?,
        email: map['email'] as String?,
        consentGiven: map['consentGiven'] as bool? ?? false,
        linkedCaregiverUid: map['linkedCaregiverUid'] as String?,
        fcmToken: map['fcmToken'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'email': email,
        'consentGiven': consentGiven,
        'linkedCaregiverUid': linkedCaregiverUid,
        'fcmToken': fcmToken,
      };

  CaregiverContact toEntity() => CaregiverContact(
        name: name,
        phone: phone,
        email: email,
        consentGiven: consentGiven,
        linkedCaregiverUid: linkedCaregiverUid,
        fcmToken: fcmToken,
      );

  factory CaregiverContactModel.fromEntity(CaregiverContact e) =>
      CaregiverContactModel(
        name: e.name,
        phone: e.phone,
        email: e.email,
        consentGiven: e.consentGiven,
        linkedCaregiverUid: e.linkedCaregiverUid,
        fcmToken: e.fcmToken,
      );
}