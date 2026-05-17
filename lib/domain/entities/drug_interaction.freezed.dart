// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'drug_interaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$DrugInteraction {
  String get id => throw _privateConstructorUsedError;
  String get uid => throw _privateConstructorUsedError;
  List<String> get medIds => throw _privateConstructorUsedError;
  InteractionWarningLevel get warningLevel =>
      throw _privateConstructorUsedError;
  String get provider => throw _privateConstructorUsedError;
  String get aiMessage =>
      throw _privateConstructorUsedError; // Zorunlu yasal uyarı içinde sarılmış mesaj
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get expiresAt => throw _privateConstructorUsedError;

  /// Create a copy of DrugInteraction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DrugInteractionCopyWith<DrugInteraction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DrugInteractionCopyWith<$Res> {
  factory $DrugInteractionCopyWith(
    DrugInteraction value,
    $Res Function(DrugInteraction) then,
  ) = _$DrugInteractionCopyWithImpl<$Res, DrugInteraction>;
  @useResult
  $Res call({
    String id,
    String uid,
    List<String> medIds,
    InteractionWarningLevel warningLevel,
    String provider,
    String aiMessage,
    DateTime createdAt,
    DateTime? expiresAt,
  });
}

/// @nodoc
class _$DrugInteractionCopyWithImpl<$Res, $Val extends DrugInteraction>
    implements $DrugInteractionCopyWith<$Res> {
  _$DrugInteractionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DrugInteraction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? uid = null,
    Object? medIds = null,
    Object? warningLevel = null,
    Object? provider = null,
    Object? aiMessage = null,
    Object? createdAt = null,
    Object? expiresAt = freezed,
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
            medIds: null == medIds
                ? _value.medIds
                : medIds // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            warningLevel: null == warningLevel
                ? _value.warningLevel
                : warningLevel // ignore: cast_nullable_to_non_nullable
                      as InteractionWarningLevel,
            provider: null == provider
                ? _value.provider
                : provider // ignore: cast_nullable_to_non_nullable
                      as String,
            aiMessage: null == aiMessage
                ? _value.aiMessage
                : aiMessage // ignore: cast_nullable_to_non_nullable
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
abstract class _$$DrugInteractionImplCopyWith<$Res>
    implements $DrugInteractionCopyWith<$Res> {
  factory _$$DrugInteractionImplCopyWith(
    _$DrugInteractionImpl value,
    $Res Function(_$DrugInteractionImpl) then,
  ) = __$$DrugInteractionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String uid,
    List<String> medIds,
    InteractionWarningLevel warningLevel,
    String provider,
    String aiMessage,
    DateTime createdAt,
    DateTime? expiresAt,
  });
}

/// @nodoc
class __$$DrugInteractionImplCopyWithImpl<$Res>
    extends _$DrugInteractionCopyWithImpl<$Res, _$DrugInteractionImpl>
    implements _$$DrugInteractionImplCopyWith<$Res> {
  __$$DrugInteractionImplCopyWithImpl(
    _$DrugInteractionImpl _value,
    $Res Function(_$DrugInteractionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DrugInteraction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? uid = null,
    Object? medIds = null,
    Object? warningLevel = null,
    Object? provider = null,
    Object? aiMessage = null,
    Object? createdAt = null,
    Object? expiresAt = freezed,
  }) {
    return _then(
      _$DrugInteractionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        uid: null == uid
            ? _value.uid
            : uid // ignore: cast_nullable_to_non_nullable
                  as String,
        medIds: null == medIds
            ? _value._medIds
            : medIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        warningLevel: null == warningLevel
            ? _value.warningLevel
            : warningLevel // ignore: cast_nullable_to_non_nullable
                  as InteractionWarningLevel,
        provider: null == provider
            ? _value.provider
            : provider // ignore: cast_nullable_to_non_nullable
                  as String,
        aiMessage: null == aiMessage
            ? _value.aiMessage
            : aiMessage // ignore: cast_nullable_to_non_nullable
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

class _$DrugInteractionImpl implements _DrugInteraction {
  const _$DrugInteractionImpl({
    required this.id,
    required this.uid,
    required final List<String> medIds,
    required this.warningLevel,
    required this.provider,
    required this.aiMessage,
    required this.createdAt,
    this.expiresAt,
  }) : _medIds = medIds;

  @override
  final String id;
  @override
  final String uid;
  final List<String> _medIds;
  @override
  List<String> get medIds {
    if (_medIds is EqualUnmodifiableListView) return _medIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_medIds);
  }

  @override
  final InteractionWarningLevel warningLevel;
  @override
  final String provider;
  @override
  final String aiMessage;
  // Zorunlu yasal uyarı içinde sarılmış mesaj
  @override
  final DateTime createdAt;
  @override
  final DateTime? expiresAt;

  @override
  String toString() {
    return 'DrugInteraction(id: $id, uid: $uid, medIds: $medIds, warningLevel: $warningLevel, provider: $provider, aiMessage: $aiMessage, createdAt: $createdAt, expiresAt: $expiresAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DrugInteractionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.uid, uid) || other.uid == uid) &&
            const DeepCollectionEquality().equals(other._medIds, _medIds) &&
            (identical(other.warningLevel, warningLevel) ||
                other.warningLevel == warningLevel) &&
            (identical(other.provider, provider) ||
                other.provider == provider) &&
            (identical(other.aiMessage, aiMessage) ||
                other.aiMessage == aiMessage) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    uid,
    const DeepCollectionEquality().hash(_medIds),
    warningLevel,
    provider,
    aiMessage,
    createdAt,
    expiresAt,
  );

  /// Create a copy of DrugInteraction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DrugInteractionImplCopyWith<_$DrugInteractionImpl> get copyWith =>
      __$$DrugInteractionImplCopyWithImpl<_$DrugInteractionImpl>(
        this,
        _$identity,
      );
}

abstract class _DrugInteraction implements DrugInteraction {
  const factory _DrugInteraction({
    required final String id,
    required final String uid,
    required final List<String> medIds,
    required final InteractionWarningLevel warningLevel,
    required final String provider,
    required final String aiMessage,
    required final DateTime createdAt,
    final DateTime? expiresAt,
  }) = _$DrugInteractionImpl;

  @override
  String get id;
  @override
  String get uid;
  @override
  List<String> get medIds;
  @override
  InteractionWarningLevel get warningLevel;
  @override
  String get provider;
  @override
  String get aiMessage; // Zorunlu yasal uyarı içinde sarılmış mesaj
  @override
  DateTime get createdAt;
  @override
  DateTime? get expiresAt;

  /// Create a copy of DrugInteraction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DrugInteractionImplCopyWith<_$DrugInteractionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
