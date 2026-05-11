// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Reminder {
  String get id => throw _privateConstructorUsedError;
  String get uid => throw _privateConstructorUsedError;
  String get medId => throw _privateConstructorUsedError;
  String get scheduleId => throw _privateConstructorUsedError;
  String get medicationName =>
      throw _privateConstructorUsedError; // denormalized — UI'da sorgu yapmadan gösterim
  String get dosage => throw _privateConstructorUsedError; // denormalized
  DateTime get plannedAt => throw _privateConstructorUsedError;

  /// İlk planlanan doz saati (ertelemeden önce). Takvimde hem kayıt hem yeni saat gösterilir.
  DateTime? get originalPlannedAt => throw _privateConstructorUsedError;
  ReminderStatus get status => throw _privateConstructorUsedError;
  DateTime? get sentAt => throw _privateConstructorUsedError;
  DateTime? get ackedAt => throw _privateConstructorUsedError;
  DateTime? get snoozedUntil => throw _privateConstructorUsedError;
  int get snoozeCount => throw _privateConstructorUsedError;
  DateTime? get missedAt => throw _privateConstructorUsedError;

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReminderCopyWith<Reminder> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReminderCopyWith<$Res> {
  factory $ReminderCopyWith(Reminder value, $Res Function(Reminder) then) =
      _$ReminderCopyWithImpl<$Res, Reminder>;
  @useResult
  $Res call({
    String id,
    String uid,
    String medId,
    String scheduleId,
    String medicationName,
    String dosage,
    DateTime plannedAt,
    DateTime? originalPlannedAt,
    ReminderStatus status,
    DateTime? sentAt,
    DateTime? ackedAt,
    DateTime? snoozedUntil,
    int snoozeCount,
    DateTime? missedAt,
  });
}

/// @nodoc
class _$ReminderCopyWithImpl<$Res, $Val extends Reminder>
    implements $ReminderCopyWith<$Res> {
  _$ReminderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? uid = null,
    Object? medId = null,
    Object? scheduleId = null,
    Object? medicationName = null,
    Object? dosage = null,
    Object? plannedAt = null,
    Object? originalPlannedAt = freezed,
    Object? status = null,
    Object? sentAt = freezed,
    Object? ackedAt = freezed,
    Object? snoozedUntil = freezed,
    Object? snoozeCount = null,
    Object? missedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            uid: null == uid
                ? _value.uid
                : uid // ignore: cast_nullable_to_non_nullable
                      as String,
            medId: null == medId
                ? _value.medId
                : medId // ignore: cast_nullable_to_non_nullable
                      as String,
            scheduleId: null == scheduleId
                ? _value.scheduleId
                : scheduleId // ignore: cast_nullable_to_non_nullable
                      as String,
            medicationName: null == medicationName
                ? _value.medicationName
                : medicationName // ignore: cast_nullable_to_non_nullable
                      as String,
            dosage: null == dosage
                ? _value.dosage
                : dosage // ignore: cast_nullable_to_non_nullable
                      as String,
            plannedAt: null == plannedAt
                ? _value.plannedAt
                : plannedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            originalPlannedAt: freezed == originalPlannedAt
                ? _value.originalPlannedAt
                : originalPlannedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as ReminderStatus,
            sentAt: freezed == sentAt
                ? _value.sentAt
                : sentAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            ackedAt: freezed == ackedAt
                ? _value.ackedAt
                : ackedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            snoozedUntil: freezed == snoozedUntil
                ? _value.snoozedUntil
                : snoozedUntil // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            snoozeCount: null == snoozeCount
                ? _value.snoozeCount
                : snoozeCount // ignore: cast_nullable_to_non_nullable
                      as int,
            missedAt: freezed == missedAt
                ? _value.missedAt
                : missedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ReminderImplCopyWith<$Res>
    implements $ReminderCopyWith<$Res> {
  factory _$$ReminderImplCopyWith(
    _$ReminderImpl value,
    $Res Function(_$ReminderImpl) then,
  ) = __$$ReminderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String uid,
    String medId,
    String scheduleId,
    String medicationName,
    String dosage,
    DateTime plannedAt,
    DateTime? originalPlannedAt,
    ReminderStatus status,
    DateTime? sentAt,
    DateTime? ackedAt,
    DateTime? snoozedUntil,
    int snoozeCount,
    DateTime? missedAt,
  });
}

/// @nodoc
class __$$ReminderImplCopyWithImpl<$Res>
    extends _$ReminderCopyWithImpl<$Res, _$ReminderImpl>
    implements _$$ReminderImplCopyWith<$Res> {
  __$$ReminderImplCopyWithImpl(
    _$ReminderImpl _value,
    $Res Function(_$ReminderImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? uid = null,
    Object? medId = null,
    Object? scheduleId = null,
    Object? medicationName = null,
    Object? dosage = null,
    Object? plannedAt = null,
    Object? originalPlannedAt = freezed,
    Object? status = null,
    Object? sentAt = freezed,
    Object? ackedAt = freezed,
    Object? snoozedUntil = freezed,
    Object? snoozeCount = null,
    Object? missedAt = freezed,
  }) {
    return _then(
      _$ReminderImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        uid: null == uid
            ? _value.uid
            : uid // ignore: cast_nullable_to_non_nullable
                  as String,
        medId: null == medId
            ? _value.medId
            : medId // ignore: cast_nullable_to_non_nullable
                  as String,
        scheduleId: null == scheduleId
            ? _value.scheduleId
            : scheduleId // ignore: cast_nullable_to_non_nullable
                  as String,
        medicationName: null == medicationName
            ? _value.medicationName
            : medicationName // ignore: cast_nullable_to_non_nullable
                  as String,
        dosage: null == dosage
            ? _value.dosage
            : dosage // ignore: cast_nullable_to_non_nullable
                  as String,
        plannedAt: null == plannedAt
            ? _value.plannedAt
            : plannedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        originalPlannedAt: freezed == originalPlannedAt
            ? _value.originalPlannedAt
            : originalPlannedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as ReminderStatus,
        sentAt: freezed == sentAt
            ? _value.sentAt
            : sentAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        ackedAt: freezed == ackedAt
            ? _value.ackedAt
            : ackedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        snoozedUntil: freezed == snoozedUntil
            ? _value.snoozedUntil
            : snoozedUntil // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        snoozeCount: null == snoozeCount
            ? _value.snoozeCount
            : snoozeCount // ignore: cast_nullable_to_non_nullable
                  as int,
        missedAt: freezed == missedAt
            ? _value.missedAt
            : missedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

class _$ReminderImpl implements _Reminder {
  const _$ReminderImpl({
    required this.id,
    required this.uid,
    required this.medId,
    required this.scheduleId,
    required this.medicationName,
    required this.dosage,
    required this.plannedAt,
    this.originalPlannedAt,
    required this.status,
    this.sentAt,
    this.ackedAt,
    this.snoozedUntil,
    this.snoozeCount = 0,
    this.missedAt,
  });

  @override
  final String id;
  @override
  final String uid;
  @override
  final String medId;
  @override
  final String scheduleId;
  @override
  final String medicationName;
  // denormalized — UI'da sorgu yapmadan gösterim
  @override
  final String dosage;
  // denormalized
  @override
  final DateTime plannedAt;

  /// İlk planlanan doz saati (ertelemeden önce). Takvimde hem kayıt hem yeni saat gösterilir.
  @override
  final DateTime? originalPlannedAt;
  @override
  final ReminderStatus status;
  @override
  final DateTime? sentAt;
  @override
  final DateTime? ackedAt;
  @override
  final DateTime? snoozedUntil;
  @override
  @JsonKey()
  final int snoozeCount;
  @override
  final DateTime? missedAt;

  @override
  String toString() {
    return 'Reminder(id: $id, uid: $uid, medId: $medId, scheduleId: $scheduleId, medicationName: $medicationName, dosage: $dosage, plannedAt: $plannedAt, originalPlannedAt: $originalPlannedAt, status: $status, sentAt: $sentAt, ackedAt: $ackedAt, snoozedUntil: $snoozedUntil, snoozeCount: $snoozeCount, missedAt: $missedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReminderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.medId, medId) || other.medId == medId) &&
            (identical(other.scheduleId, scheduleId) ||
                other.scheduleId == scheduleId) &&
            (identical(other.medicationName, medicationName) ||
                other.medicationName == medicationName) &&
            (identical(other.dosage, dosage) || other.dosage == dosage) &&
            (identical(other.plannedAt, plannedAt) ||
                other.plannedAt == plannedAt) &&
            (identical(other.originalPlannedAt, originalPlannedAt) ||
                other.originalPlannedAt == originalPlannedAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.sentAt, sentAt) || other.sentAt == sentAt) &&
            (identical(other.ackedAt, ackedAt) || other.ackedAt == ackedAt) &&
            (identical(other.snoozedUntil, snoozedUntil) ||
                other.snoozedUntil == snoozedUntil) &&
            (identical(other.snoozeCount, snoozeCount) ||
                other.snoozeCount == snoozeCount) &&
            (identical(other.missedAt, missedAt) ||
                other.missedAt == missedAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    uid,
    medId,
    scheduleId,
    medicationName,
    dosage,
    plannedAt,
    originalPlannedAt,
    status,
    sentAt,
    ackedAt,
    snoozedUntil,
    snoozeCount,
    missedAt,
  );

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReminderImplCopyWith<_$ReminderImpl> get copyWith =>
      __$$ReminderImplCopyWithImpl<_$ReminderImpl>(this, _$identity);
}

abstract class _Reminder implements Reminder {
  const factory _Reminder({
    required final String id,
    required final String uid,
    required final String medId,
    required final String scheduleId,
    required final String medicationName,
    required final String dosage,
    required final DateTime plannedAt,
    final DateTime? originalPlannedAt,
    required final ReminderStatus status,
    final DateTime? sentAt,
    final DateTime? ackedAt,
    final DateTime? snoozedUntil,
    final int snoozeCount,
    final DateTime? missedAt,
  }) = _$ReminderImpl;

  @override
  String get id;
  @override
  String get uid;
  @override
  String get medId;
  @override
  String get scheduleId;
  @override
  String get medicationName; // denormalized — UI'da sorgu yapmadan gösterim
  @override
  String get dosage; // denormalized
  @override
  DateTime get plannedAt;

  /// İlk planlanan doz saati (ertelemeden önce). Takvimde hem kayıt hem yeni saat gösterilir.
  @override
  DateTime? get originalPlannedAt;
  @override
  ReminderStatus get status;
  @override
  DateTime? get sentAt;
  @override
  DateTime? get ackedAt;
  @override
  DateTime? get snoozedUntil;
  @override
  int get snoozeCount;
  @override
  DateTime? get missedAt;

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReminderImplCopyWith<_$ReminderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
