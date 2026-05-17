// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AppUser {
  String get uid => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get displayName => throw _privateConstructorUsedError;
  NotificationPrefs get notificationPrefs => throw _privateConstructorUsedError;
  CaregiverContact? get caregiverContact => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppUserCopyWith<AppUser> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppUserCopyWith<$Res> {
  factory $AppUserCopyWith(AppUser value, $Res Function(AppUser) then) =
      _$AppUserCopyWithImpl<$Res, AppUser>;
  @useResult
  $Res call({
    String uid,
    String email,
    String displayName,
    NotificationPrefs notificationPrefs,
    CaregiverContact? caregiverContact,
    DateTime createdAt,
  });

  $NotificationPrefsCopyWith<$Res> get notificationPrefs;
  $CaregiverContactCopyWith<$Res>? get caregiverContact;
}

/// @nodoc
class _$AppUserCopyWithImpl<$Res, $Val extends AppUser>
    implements $AppUserCopyWith<$Res> {
  _$AppUserCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? email = null,
    Object? displayName = null,
    Object? notificationPrefs = null,
    Object? caregiverContact = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            uid: null == uid
                ? _value.uid
                : uid // ignore: cast_nullable_to_non_nullable
                      as String,
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            displayName: null == displayName
                ? _value.displayName
                : displayName // ignore: cast_nullable_to_non_nullable
                      as String,
            notificationPrefs: null == notificationPrefs
                ? _value.notificationPrefs
                : notificationPrefs // ignore: cast_nullable_to_non_nullable
                      as NotificationPrefs,
            caregiverContact: freezed == caregiverContact
                ? _value.caregiverContact
                : caregiverContact // ignore: cast_nullable_to_non_nullable
                      as CaregiverContact?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NotificationPrefsCopyWith<$Res> get notificationPrefs {
    return $NotificationPrefsCopyWith<$Res>(_value.notificationPrefs, (value) {
      return _then(_value.copyWith(notificationPrefs: value) as $Val);
    });
  }

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CaregiverContactCopyWith<$Res>? get caregiverContact {
    if (_value.caregiverContact == null) {
      return null;
    }

    return $CaregiverContactCopyWith<$Res>(_value.caregiverContact!, (value) {
      return _then(_value.copyWith(caregiverContact: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AppUserImplCopyWith<$Res> implements $AppUserCopyWith<$Res> {
  factory _$$AppUserImplCopyWith(
    _$AppUserImpl value,
    $Res Function(_$AppUserImpl) then,
  ) = __$$AppUserImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String uid,
    String email,
    String displayName,
    NotificationPrefs notificationPrefs,
    CaregiverContact? caregiverContact,
    DateTime createdAt,
  });

  @override
  $NotificationPrefsCopyWith<$Res> get notificationPrefs;
  @override
  $CaregiverContactCopyWith<$Res>? get caregiverContact;
}

/// @nodoc
class __$$AppUserImplCopyWithImpl<$Res>
    extends _$AppUserCopyWithImpl<$Res, _$AppUserImpl>
    implements _$$AppUserImplCopyWith<$Res> {
  __$$AppUserImplCopyWithImpl(
    _$AppUserImpl _value,
    $Res Function(_$AppUserImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? email = null,
    Object? displayName = null,
    Object? notificationPrefs = null,
    Object? caregiverContact = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$AppUserImpl(
        uid: null == uid
            ? _value.uid
            : uid // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        displayName: null == displayName
            ? _value.displayName
            : displayName // ignore: cast_nullable_to_non_nullable
                  as String,
        notificationPrefs: null == notificationPrefs
            ? _value.notificationPrefs
            : notificationPrefs // ignore: cast_nullable_to_non_nullable
                  as NotificationPrefs,
        caregiverContact: freezed == caregiverContact
            ? _value.caregiverContact
            : caregiverContact // ignore: cast_nullable_to_non_nullable
                  as CaregiverContact?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$AppUserImpl implements _AppUser {
  const _$AppUserImpl({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.notificationPrefs,
    this.caregiverContact,
    required this.createdAt,
  });

  @override
  final String uid;
  @override
  final String email;
  @override
  final String displayName;
  @override
  final NotificationPrefs notificationPrefs;
  @override
  final CaregiverContact? caregiverContact;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'AppUser(uid: $uid, email: $email, displayName: $displayName, notificationPrefs: $notificationPrefs, caregiverContact: $caregiverContact, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppUserImpl &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.notificationPrefs, notificationPrefs) ||
                other.notificationPrefs == notificationPrefs) &&
            (identical(other.caregiverContact, caregiverContact) ||
                other.caregiverContact == caregiverContact) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    uid,
    email,
    displayName,
    notificationPrefs,
    caregiverContact,
    createdAt,
  );

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AppUserImplCopyWith<_$AppUserImpl> get copyWith =>
      __$$AppUserImplCopyWithImpl<_$AppUserImpl>(this, _$identity);
}

abstract class _AppUser implements AppUser {
  const factory _AppUser({
    required final String uid,
    required final String email,
    required final String displayName,
    required final NotificationPrefs notificationPrefs,
    final CaregiverContact? caregiverContact,
    required final DateTime createdAt,
  }) = _$AppUserImpl;

  @override
  String get uid;
  @override
  String get email;
  @override
  String get displayName;
  @override
  NotificationPrefs get notificationPrefs;
  @override
  CaregiverContact? get caregiverContact;
  @override
  DateTime get createdAt;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AppUserImplCopyWith<_$AppUserImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$NotificationPrefs {
  bool get localEnabled => throw _privateConstructorUsedError;
  bool get fcmEnabled => throw _privateConstructorUsedError;
  int get defaultSnoozeMinutes => throw _privateConstructorUsedError;
  String get language => throw _privateConstructorUsedError;

  /// TTS konuşma hızı: 0.5 (yavaş) — 2.0 (hızlı). Varsayılan: 1.0
  double get speechRate => throw _privateConstructorUsedError;

  /// Phase 6: Grace süresi sonunda MISSED kontrolü çalışsın mı?
  bool get missedCheckEnabled => throw _privateConstructorUsedError;

  /// Phase 6: MISSED olduğunda bakıcıya escalationEvents yazılsın mı?
  bool get notifyCaregiverOnMissed => throw _privateConstructorUsedError;

  /// Phase 6: MISSED kontrolü gecikmesi (dakika) — 15, 30 veya 60.
  int get missedGraceMinutes => throw _privateConstructorUsedError;

  /// Create a copy of NotificationPrefs
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NotificationPrefsCopyWith<NotificationPrefs> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotificationPrefsCopyWith<$Res> {
  factory $NotificationPrefsCopyWith(
    NotificationPrefs value,
    $Res Function(NotificationPrefs) then,
  ) = _$NotificationPrefsCopyWithImpl<$Res, NotificationPrefs>;
  @useResult
  $Res call({
    bool localEnabled,
    bool fcmEnabled,
    int defaultSnoozeMinutes,
    String language,
    double speechRate,
    bool missedCheckEnabled,
    bool notifyCaregiverOnMissed,
    int missedGraceMinutes,
  });
}

/// @nodoc
class _$NotificationPrefsCopyWithImpl<$Res, $Val extends NotificationPrefs>
    implements $NotificationPrefsCopyWith<$Res> {
  _$NotificationPrefsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NotificationPrefs
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? localEnabled = null,
    Object? fcmEnabled = null,
    Object? defaultSnoozeMinutes = null,
    Object? language = null,
    Object? speechRate = null,
    Object? missedCheckEnabled = null,
    Object? notifyCaregiverOnMissed = null,
    Object? missedGraceMinutes = null,
  }) {
    return _then(
      _value.copyWith(
            localEnabled: null == localEnabled
                ? _value.localEnabled
                : localEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            fcmEnabled: null == fcmEnabled
                ? _value.fcmEnabled
                : fcmEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            defaultSnoozeMinutes: null == defaultSnoozeMinutes
                ? _value.defaultSnoozeMinutes
                : defaultSnoozeMinutes // ignore: cast_nullable_to_non_nullable
                      as int,
            language: null == language
                ? _value.language
                : language // ignore: cast_nullable_to_non_nullable
                      as String,
            speechRate: null == speechRate
                ? _value.speechRate
                : speechRate // ignore: cast_nullable_to_non_nullable
                      as double,
            missedCheckEnabled: null == missedCheckEnabled
                ? _value.missedCheckEnabled
                : missedCheckEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            notifyCaregiverOnMissed: null == notifyCaregiverOnMissed
                ? _value.notifyCaregiverOnMissed
                : notifyCaregiverOnMissed // ignore: cast_nullable_to_non_nullable
                      as bool,
            missedGraceMinutes: null == missedGraceMinutes
                ? _value.missedGraceMinutes
                : missedGraceMinutes // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NotificationPrefsImplCopyWith<$Res>
    implements $NotificationPrefsCopyWith<$Res> {
  factory _$$NotificationPrefsImplCopyWith(
    _$NotificationPrefsImpl value,
    $Res Function(_$NotificationPrefsImpl) then,
  ) = __$$NotificationPrefsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool localEnabled,
    bool fcmEnabled,
    int defaultSnoozeMinutes,
    String language,
    double speechRate,
    bool missedCheckEnabled,
    bool notifyCaregiverOnMissed,
    int missedGraceMinutes,
  });
}

/// @nodoc
class __$$NotificationPrefsImplCopyWithImpl<$Res>
    extends _$NotificationPrefsCopyWithImpl<$Res, _$NotificationPrefsImpl>
    implements _$$NotificationPrefsImplCopyWith<$Res> {
  __$$NotificationPrefsImplCopyWithImpl(
    _$NotificationPrefsImpl _value,
    $Res Function(_$NotificationPrefsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NotificationPrefs
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? localEnabled = null,
    Object? fcmEnabled = null,
    Object? defaultSnoozeMinutes = null,
    Object? language = null,
    Object? speechRate = null,
    Object? missedCheckEnabled = null,
    Object? notifyCaregiverOnMissed = null,
    Object? missedGraceMinutes = null,
  }) {
    return _then(
      _$NotificationPrefsImpl(
        localEnabled: null == localEnabled
            ? _value.localEnabled
            : localEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        fcmEnabled: null == fcmEnabled
            ? _value.fcmEnabled
            : fcmEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        defaultSnoozeMinutes: null == defaultSnoozeMinutes
            ? _value.defaultSnoozeMinutes
            : defaultSnoozeMinutes // ignore: cast_nullable_to_non_nullable
                  as int,
        language: null == language
            ? _value.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        speechRate: null == speechRate
            ? _value.speechRate
            : speechRate // ignore: cast_nullable_to_non_nullable
                  as double,
        missedCheckEnabled: null == missedCheckEnabled
            ? _value.missedCheckEnabled
            : missedCheckEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        notifyCaregiverOnMissed: null == notifyCaregiverOnMissed
            ? _value.notifyCaregiverOnMissed
            : notifyCaregiverOnMissed // ignore: cast_nullable_to_non_nullable
                  as bool,
        missedGraceMinutes: null == missedGraceMinutes
            ? _value.missedGraceMinutes
            : missedGraceMinutes // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$NotificationPrefsImpl implements _NotificationPrefs {
  const _$NotificationPrefsImpl({
    this.localEnabled = true,
    this.fcmEnabled = true,
    this.defaultSnoozeMinutes = 10,
    this.language = 'tr',
    this.speechRate = 1.0,
    this.missedCheckEnabled = true,
    this.notifyCaregiverOnMissed = true,
    this.missedGraceMinutes = 30,
  });

  @override
  @JsonKey()
  final bool localEnabled;
  @override
  @JsonKey()
  final bool fcmEnabled;
  @override
  @JsonKey()
  final int defaultSnoozeMinutes;
  @override
  @JsonKey()
  final String language;

  /// TTS konuşma hızı: 0.5 (yavaş) — 2.0 (hızlı). Varsayılan: 1.0
  @override
  @JsonKey()
  final double speechRate;

  /// Phase 6: Grace süresi sonunda MISSED kontrolü çalışsın mı?
  @override
  @JsonKey()
  final bool missedCheckEnabled;

  /// Phase 6: MISSED olduğunda bakıcıya escalationEvents yazılsın mı?
  @override
  @JsonKey()
  final bool notifyCaregiverOnMissed;

  /// Phase 6: MISSED kontrolü gecikmesi (dakika) — 15, 30 veya 60.
  @override
  @JsonKey()
  final int missedGraceMinutes;

  @override
  String toString() {
    return 'NotificationPrefs(localEnabled: $localEnabled, fcmEnabled: $fcmEnabled, defaultSnoozeMinutes: $defaultSnoozeMinutes, language: $language, speechRate: $speechRate, missedCheckEnabled: $missedCheckEnabled, notifyCaregiverOnMissed: $notifyCaregiverOnMissed, missedGraceMinutes: $missedGraceMinutes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationPrefsImpl &&
            (identical(other.localEnabled, localEnabled) ||
                other.localEnabled == localEnabled) &&
            (identical(other.fcmEnabled, fcmEnabled) ||
                other.fcmEnabled == fcmEnabled) &&
            (identical(other.defaultSnoozeMinutes, defaultSnoozeMinutes) ||
                other.defaultSnoozeMinutes == defaultSnoozeMinutes) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.speechRate, speechRate) ||
                other.speechRate == speechRate) &&
            (identical(other.missedCheckEnabled, missedCheckEnabled) ||
                other.missedCheckEnabled == missedCheckEnabled) &&
            (identical(
                  other.notifyCaregiverOnMissed,
                  notifyCaregiverOnMissed,
                ) ||
                other.notifyCaregiverOnMissed == notifyCaregiverOnMissed) &&
            (identical(other.missedGraceMinutes, missedGraceMinutes) ||
                other.missedGraceMinutes == missedGraceMinutes));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    localEnabled,
    fcmEnabled,
    defaultSnoozeMinutes,
    language,
    speechRate,
    missedCheckEnabled,
    notifyCaregiverOnMissed,
    missedGraceMinutes,
  );

  /// Create a copy of NotificationPrefs
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationPrefsImplCopyWith<_$NotificationPrefsImpl> get copyWith =>
      __$$NotificationPrefsImplCopyWithImpl<_$NotificationPrefsImpl>(
        this,
        _$identity,
      );
}

abstract class _NotificationPrefs implements NotificationPrefs {
  const factory _NotificationPrefs({
    final bool localEnabled,
    final bool fcmEnabled,
    final int defaultSnoozeMinutes,
    final String language,
    final double speechRate,
    final bool missedCheckEnabled,
    final bool notifyCaregiverOnMissed,
    final int missedGraceMinutes,
  }) = _$NotificationPrefsImpl;

  @override
  bool get localEnabled;
  @override
  bool get fcmEnabled;
  @override
  int get defaultSnoozeMinutes;
  @override
  String get language;

  /// TTS konuşma hızı: 0.5 (yavaş) — 2.0 (hızlı). Varsayılan: 1.0
  @override
  double get speechRate;

  /// Phase 6: Grace süresi sonunda MISSED kontrolü çalışsın mı?
  @override
  bool get missedCheckEnabled;

  /// Phase 6: MISSED olduğunda bakıcıya escalationEvents yazılsın mı?
  @override
  bool get notifyCaregiverOnMissed;

  /// Phase 6: MISSED kontrolü gecikmesi (dakika) — 15, 30 veya 60.
  @override
  int get missedGraceMinutes;

  /// Create a copy of NotificationPrefs
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NotificationPrefsImplCopyWith<_$NotificationPrefsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$CaregiverContact {
  String get name => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;

  /// CLAUDE.md Kural 7: Bu alan false iken hiçbir bakıcı bildirimi gönderilemez.
  bool get consentGiven => throw _privateConstructorUsedError;

  /// Bakıcının Firebase Auth UID — escalationEvents sorgusu için zorunlu.
  String? get linkedCaregiverUid => throw _privateConstructorUsedError;

  /// İleride hibrit FCM için (Spark relay listener yeterli).
  String? get fcmToken => throw _privateConstructorUsedError;

  /// Create a copy of CaregiverContact
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CaregiverContactCopyWith<CaregiverContact> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CaregiverContactCopyWith<$Res> {
  factory $CaregiverContactCopyWith(
    CaregiverContact value,
    $Res Function(CaregiverContact) then,
  ) = _$CaregiverContactCopyWithImpl<$Res, CaregiverContact>;
  @useResult
  $Res call({
    String name,
    String? phone,
    String? email,
    bool consentGiven,
    String? linkedCaregiverUid,
    String? fcmToken,
  });
}

/// @nodoc
class _$CaregiverContactCopyWithImpl<$Res, $Val extends CaregiverContact>
    implements $CaregiverContactCopyWith<$Res> {
  _$CaregiverContactCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CaregiverContact
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? phone = freezed,
    Object? email = freezed,
    Object? consentGiven = null,
    Object? linkedCaregiverUid = freezed,
    Object? fcmToken = freezed,
  }) {
    return _then(
      _value.copyWith(
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            phone: freezed == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String?,
            email: freezed == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String?,
            consentGiven: null == consentGiven
                ? _value.consentGiven
                : consentGiven // ignore: cast_nullable_to_non_nullable
                      as bool,
            linkedCaregiverUid: freezed == linkedCaregiverUid
                ? _value.linkedCaregiverUid
                : linkedCaregiverUid // ignore: cast_nullable_to_non_nullable
                      as String?,
            fcmToken: freezed == fcmToken
                ? _value.fcmToken
                : fcmToken // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CaregiverContactImplCopyWith<$Res>
    implements $CaregiverContactCopyWith<$Res> {
  factory _$$CaregiverContactImplCopyWith(
    _$CaregiverContactImpl value,
    $Res Function(_$CaregiverContactImpl) then,
  ) = __$$CaregiverContactImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String name,
    String? phone,
    String? email,
    bool consentGiven,
    String? linkedCaregiverUid,
    String? fcmToken,
  });
}

/// @nodoc
class __$$CaregiverContactImplCopyWithImpl<$Res>
    extends _$CaregiverContactCopyWithImpl<$Res, _$CaregiverContactImpl>
    implements _$$CaregiverContactImplCopyWith<$Res> {
  __$$CaregiverContactImplCopyWithImpl(
    _$CaregiverContactImpl _value,
    $Res Function(_$CaregiverContactImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CaregiverContact
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? phone = freezed,
    Object? email = freezed,
    Object? consentGiven = null,
    Object? linkedCaregiverUid = freezed,
    Object? fcmToken = freezed,
  }) {
    return _then(
      _$CaregiverContactImpl(
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        phone: freezed == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String?,
        email: freezed == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String?,
        consentGiven: null == consentGiven
            ? _value.consentGiven
            : consentGiven // ignore: cast_nullable_to_non_nullable
                  as bool,
        linkedCaregiverUid: freezed == linkedCaregiverUid
            ? _value.linkedCaregiverUid
            : linkedCaregiverUid // ignore: cast_nullable_to_non_nullable
                  as String?,
        fcmToken: freezed == fcmToken
            ? _value.fcmToken
            : fcmToken // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CaregiverContactImpl implements _CaregiverContact {
  const _$CaregiverContactImpl({
    required this.name,
    this.phone,
    this.email,
    this.consentGiven = false,
    this.linkedCaregiverUid,
    this.fcmToken,
  });

  @override
  final String name;
  @override
  final String? phone;
  @override
  final String? email;

  /// CLAUDE.md Kural 7: Bu alan false iken hiçbir bakıcı bildirimi gönderilemez.
  @override
  @JsonKey()
  final bool consentGiven;

  /// Bakıcının Firebase Auth UID — escalationEvents sorgusu için zorunlu.
  @override
  final String? linkedCaregiverUid;

  /// İleride hibrit FCM için (Spark relay listener yeterli).
  @override
  final String? fcmToken;

  @override
  String toString() {
    return 'CaregiverContact(name: $name, phone: $phone, email: $email, consentGiven: $consentGiven, linkedCaregiverUid: $linkedCaregiverUid, fcmToken: $fcmToken)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CaregiverContactImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.consentGiven, consentGiven) ||
                other.consentGiven == consentGiven) &&
            (identical(other.linkedCaregiverUid, linkedCaregiverUid) ||
                other.linkedCaregiverUid == linkedCaregiverUid) &&
            (identical(other.fcmToken, fcmToken) ||
                other.fcmToken == fcmToken));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    name,
    phone,
    email,
    consentGiven,
    linkedCaregiverUid,
    fcmToken,
  );

  /// Create a copy of CaregiverContact
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CaregiverContactImplCopyWith<_$CaregiverContactImpl> get copyWith =>
      __$$CaregiverContactImplCopyWithImpl<_$CaregiverContactImpl>(
        this,
        _$identity,
      );
}

abstract class _CaregiverContact implements CaregiverContact {
  const factory _CaregiverContact({
    required final String name,
    final String? phone,
    final String? email,
    final bool consentGiven,
    final String? linkedCaregiverUid,
    final String? fcmToken,
  }) = _$CaregiverContactImpl;

  @override
  String get name;
  @override
  String? get phone;
  @override
  String? get email;

  /// CLAUDE.md Kural 7: Bu alan false iken hiçbir bakıcı bildirimi gönderilemez.
  @override
  bool get consentGiven;

  /// Bakıcının Firebase Auth UID — escalationEvents sorgusu için zorunlu.
  @override
  String? get linkedCaregiverUid;

  /// İleride hibrit FCM için (Spark relay listener yeterli).
  @override
  String? get fcmToken;

  /// Create a copy of CaregiverContact
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CaregiverContactImplCopyWith<_$CaregiverContactImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
