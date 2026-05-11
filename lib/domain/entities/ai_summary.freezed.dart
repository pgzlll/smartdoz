// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AiSummary {
  String get medId => throw _privateConstructorUsedError;
  String get uid => throw _privateConstructorUsedError;
  String get provider => throw _privateConstructorUsedError;
  String get summaryText => throw _privateConstructorUsedError;
  String get disclaimer => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get expiresAt => throw _privateConstructorUsedError;

  /// Create a copy of AiSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AiSummaryCopyWith<AiSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AiSummaryCopyWith<$Res> {
  factory $AiSummaryCopyWith(AiSummary value, $Res Function(AiSummary) then) =
      _$AiSummaryCopyWithImpl<$Res, AiSummary>;
  @useResult
  $Res call({
    String medId,
    String uid,
    String provider,
    String summaryText,
    String disclaimer,
    DateTime createdAt,
    DateTime? expiresAt,
  });
}

/// @nodoc
class _$AiSummaryCopyWithImpl<$Res, $Val extends AiSummary>
    implements $AiSummaryCopyWith<$Res> {
  _$AiSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AiSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? medId = null,
    Object? uid = null,
    Object? provider = null,
    Object? summaryText = null,
    Object? disclaimer = null,
    Object? createdAt = null,
    Object? expiresAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            medId: null == medId
                ? _value.medId
                : medId // ignore: cast_nullable_to_non_nullable
                      as String,
            uid: null == uid
                ? _value.uid
                : uid // ignore: cast_nullable_to_non_nullable
                      as String,
            provider: null == provider
                ? _value.provider
                : provider // ignore: cast_nullable_to_non_nullable
                      as String,
            summaryText: null == summaryText
                ? _value.summaryText
                : summaryText // ignore: cast_nullable_to_non_nullable
                      as String,
            disclaimer: null == disclaimer
                ? _value.disclaimer
                : disclaimer // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            expiresAt: freezed == expiresAt
                ? _value.expiresAt
                : expiresAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AiSummaryImplCopyWith<$Res>
    implements $AiSummaryCopyWith<$Res> {
  factory _$$AiSummaryImplCopyWith(
    _$AiSummaryImpl value,
    $Res Function(_$AiSummaryImpl) then,
  ) = __$$AiSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String medId,
    String uid,
    String provider,
    String summaryText,
    String disclaimer,
    DateTime createdAt,
    DateTime? expiresAt,
  });
}

/// @nodoc
class __$$AiSummaryImplCopyWithImpl<$Res>
    extends _$AiSummaryCopyWithImpl<$Res, _$AiSummaryImpl>
    implements _$$AiSummaryImplCopyWith<$Res> {
  __$$AiSummaryImplCopyWithImpl(
    _$AiSummaryImpl _value,
    $Res Function(_$AiSummaryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AiSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? medId = null,
    Object? uid = null,
    Object? provider = null,
    Object? summaryText = null,
    Object? disclaimer = null,
    Object? createdAt = null,
    Object? expiresAt = freezed,
  }) {
    return _then(
      _$AiSummaryImpl(
        medId: null == medId
            ? _value.medId
            : medId // ignore: cast_nullable_to_non_nullable
                  as String,
        uid: null == uid
            ? _value.uid
            : uid // ignore: cast_nullable_to_non_nullable
                  as String,
        provider: null == provider
            ? _value.provider
            : provider // ignore: cast_nullable_to_non_nullable
                  as String,
        summaryText: null == summaryText
            ? _value.summaryText
            : summaryText // ignore: cast_nullable_to_non_nullable
                  as String,
        disclaimer: null == disclaimer
            ? _value.disclaimer
            : disclaimer // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        expiresAt: freezed == expiresAt
            ? _value.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

class _$AiSummaryImpl implements _AiSummary {
  const _$AiSummaryImpl({
    required this.medId,
    required this.uid,
    required this.provider,
    required this.summaryText,
    required this.disclaimer,
    required this.createdAt,
    this.expiresAt,
  });

  @override
  final String medId;
  @override
  final String uid;
  @override
  final String provider;
  @override
  final String summaryText;
  @override
  final String disclaimer;
  @override
  final DateTime createdAt;
  @override
  final DateTime? expiresAt;

  @override
  String toString() {
    return 'AiSummary(medId: $medId, uid: $uid, provider: $provider, summaryText: $summaryText, disclaimer: $disclaimer, createdAt: $createdAt, expiresAt: $expiresAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AiSummaryImpl &&
            (identical(other.medId, medId) || other.medId == medId) &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.summaryText, summaryText) ||
                other.summaryText == summaryText) &&
            (identical(other.disclaimer, disclaimer) ||
                other.disclaimer == disclaimer) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    medId,
    uid,
    provider,
    summaryText,
    disclaimer,
    createdAt,
    expiresAt,
  );

  /// Create a copy of AiSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AiSummaryImplCopyWith<_$AiSummaryImpl> get copyWith =>
      __$$AiSummaryImplCopyWithImpl<_$AiSummaryImpl>(this, _$identity);
}

abstract class _AiSummary implements AiSummary {
  const factory _AiSummary({
    required final String medId,
    required final String uid,
    required final String provider,
    required final String summaryText,
    required final String disclaimer,
    required final DateTime createdAt,
    final DateTime? expiresAt,
  }) = _$AiSummaryImpl;

  @override
  String get medId;
  @override
  String get uid;
  @override
  String get provider;
  @override
  String get summaryText;
  @override
  String get disclaimer;
  @override
  DateTime get createdAt;
  @override
  DateTime? get expiresAt;

  /// Create a copy of AiSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AiSummaryImplCopyWith<_$AiSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
