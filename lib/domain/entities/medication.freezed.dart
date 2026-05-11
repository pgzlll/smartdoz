// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medication.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Medication {
  String get id => throw _privateConstructorUsedError;
  String get uid => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get dosage => throw _privateConstructorUsedError;
  String get frequency => throw _privateConstructorUsedError;
  List<String> get usageTimes =>
      throw _privateConstructorUsedError; // ["08:00", "20:00"]
  MedicationDuration get duration => throw _privateConstructorUsedError;
  DateTime? get expiryDate => throw _privateConstructorUsedError;
  MedicationStock get stock => throw _privateConstructorUsedError;
  MedicationSource get source => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MedicationCopyWith<Medication> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MedicationCopyWith<$Res> {
  factory $MedicationCopyWith(
    Medication value,
    $Res Function(Medication) then,
  ) = _$MedicationCopyWithImpl<$Res, Medication>;
  @useResult
  $Res call({
    String id,
    String uid,
    String name,
    String dosage,
    String frequency,
    List<String> usageTimes,
    MedicationDuration duration,
    DateTime? expiryDate,
    MedicationStock stock,
    MedicationSource source,
    DateTime createdAt,
  });

  $MedicationDurationCopyWith<$Res> get duration;
  $MedicationStockCopyWith<$Res> get stock;
}

/// @nodoc
class _$MedicationCopyWithImpl<$Res, $Val extends Medication>
    implements $MedicationCopyWith<$Res> {
  _$MedicationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? uid = null,
    Object? name = null,
    Object? dosage = null,
    Object? frequency = null,
    Object? usageTimes = null,
    Object? duration = null,
    Object? expiryDate = freezed,
    Object? stock = null,
    Object? source = null,
    Object? createdAt = null,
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
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            dosage: null == dosage
                ? _value.dosage
                : dosage // ignore: cast_nullable_to_non_nullable
                      as String,
            frequency: null == frequency
                ? _value.frequency
                : frequency // ignore: cast_nullable_to_non_nullable
                      as String,
            usageTimes: null == usageTimes
                ? _value.usageTimes
                : usageTimes // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            duration: null == duration
                ? _value.duration
                : duration // ignore: cast_nullable_to_non_nullable
                      as MedicationDuration,
            expiryDate: freezed == expiryDate
                ? _value.expiryDate
                : expiryDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            stock: null == stock
                ? _value.stock
                : stock // ignore: cast_nullable_to_non_nullable
                      as MedicationStock,
            source: null == source
                ? _value.source
                : source // ignore: cast_nullable_to_non_nullable
                      as MedicationSource,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MedicationDurationCopyWith<$Res> get duration {
    return $MedicationDurationCopyWith<$Res>(_value.duration, (value) {
      return _then(_value.copyWith(duration: value) as $Val);
    });
  }

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MedicationStockCopyWith<$Res> get stock {
    return $MedicationStockCopyWith<$Res>(_value.stock, (value) {
      return _then(_value.copyWith(stock: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MedicationImplCopyWith<$Res>
    implements $MedicationCopyWith<$Res> {
  factory _$$MedicationImplCopyWith(
    _$MedicationImpl value,
    $Res Function(_$MedicationImpl) then,
  ) = __$$MedicationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String uid,
    String name,
    String dosage,
    String frequency,
    List<String> usageTimes,
    MedicationDuration duration,
    DateTime? expiryDate,
    MedicationStock stock,
    MedicationSource source,
    DateTime createdAt,
  });

  @override
  $MedicationDurationCopyWith<$Res> get duration;
  @override
  $MedicationStockCopyWith<$Res> get stock;
}

/// @nodoc
class __$$MedicationImplCopyWithImpl<$Res>
    extends _$MedicationCopyWithImpl<$Res, _$MedicationImpl>
    implements _$$MedicationImplCopyWith<$Res> {
  __$$MedicationImplCopyWithImpl(
    _$MedicationImpl _value,
    $Res Function(_$MedicationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? uid = null,
    Object? name = null,
    Object? dosage = null,
    Object? frequency = null,
    Object? usageTimes = null,
    Object? duration = null,
    Object? expiryDate = freezed,
    Object? stock = null,
    Object? source = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$MedicationImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        uid: null == uid
            ? _value.uid
            : uid // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        dosage: null == dosage
            ? _value.dosage
            : dosage // ignore: cast_nullable_to_non_nullable
                  as String,
        frequency: null == frequency
            ? _value.frequency
            : frequency // ignore: cast_nullable_to_non_nullable
                  as String,
        usageTimes: null == usageTimes
            ? _value._usageTimes
            : usageTimes // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        duration: null == duration
            ? _value.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as MedicationDuration,
        expiryDate: freezed == expiryDate
            ? _value.expiryDate
            : expiryDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        stock: null == stock
            ? _value.stock
            : stock // ignore: cast_nullable_to_non_nullable
                  as MedicationStock,
        source: null == source
            ? _value.source
            : source // ignore: cast_nullable_to_non_nullable
                  as MedicationSource,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$MedicationImpl implements _Medication {
  const _$MedicationImpl({
    required this.id,
    required this.uid,
    required this.name,
    required this.dosage,
    required this.frequency,
    required final List<String> usageTimes,
    required this.duration,
    this.expiryDate,
    required this.stock,
    required this.source,
    required this.createdAt,
  }) : _usageTimes = usageTimes;

  @override
  final String id;
  @override
  final String uid;
  @override
  final String name;
  @override
  final String dosage;
  @override
  final String frequency;
  final List<String> _usageTimes;
  @override
  List<String> get usageTimes {
    if (_usageTimes is EqualUnmodifiableListView) return _usageTimes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_usageTimes);
  }

  // ["08:00", "20:00"]
  @override
  final MedicationDuration duration;
  @override
  final DateTime? expiryDate;
  @override
  final MedicationStock stock;
  @override
  final MedicationSource source;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'Medication(id: $id, uid: $uid, name: $name, dosage: $dosage, frequency: $frequency, usageTimes: $usageTimes, duration: $duration, expiryDate: $expiryDate, stock: $stock, source: $source, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MedicationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.dosage, dosage) || other.dosage == dosage) &&
            (identical(other.frequency, frequency) ||
                other.frequency == frequency) &&
            const DeepCollectionEquality().equals(
              other._usageTimes,
              _usageTimes,
            ) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.stock, stock) || other.stock == stock) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    uid,
    name,
    dosage,
    frequency,
    const DeepCollectionEquality().hash(_usageTimes),
    duration,
    expiryDate,
    stock,
    source,
    createdAt,
  );

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MedicationImplCopyWith<_$MedicationImpl> get copyWith =>
      __$$MedicationImplCopyWithImpl<_$MedicationImpl>(this, _$identity);
}

abstract class _Medication implements Medication {
  const factory _Medication({
    required final String id,
    required final String uid,
    required final String name,
    required final String dosage,
    required final String frequency,
    required final List<String> usageTimes,
    required final MedicationDuration duration,
    final DateTime? expiryDate,
    required final MedicationStock stock,
    required final MedicationSource source,
    required final DateTime createdAt,
  }) = _$MedicationImpl;

  @override
  String get id;
  @override
  String get uid;
  @override
  String get name;
  @override
  String get dosage;
  @override
  String get frequency;
  @override
  List<String> get usageTimes; // ["08:00", "20:00"]
  @override
  MedicationDuration get duration;
  @override
  DateTime? get expiryDate;
  @override
  MedicationStock get stock;
  @override
  MedicationSource get source;
  @override
  DateTime get createdAt;

  /// Create a copy of Medication
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MedicationImplCopyWith<_$MedicationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$MedicationDuration {
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime? get endDate => throw _privateConstructorUsedError;

  /// Create a copy of MedicationDuration
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MedicationDurationCopyWith<MedicationDuration> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MedicationDurationCopyWith<$Res> {
  factory $MedicationDurationCopyWith(
    MedicationDuration value,
    $Res Function(MedicationDuration) then,
  ) = _$MedicationDurationCopyWithImpl<$Res, MedicationDuration>;
  @useResult
  $Res call({DateTime startDate, DateTime? endDate});
}

/// @nodoc
class _$MedicationDurationCopyWithImpl<$Res, $Val extends MedicationDuration>
    implements $MedicationDurationCopyWith<$Res> {
  _$MedicationDurationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MedicationDuration
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? startDate = null, Object? endDate = freezed}) {
    return _then(
      _value.copyWith(
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            endDate: freezed == endDate
                ? _value.endDate
                : endDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MedicationDurationImplCopyWith<$Res>
    implements $MedicationDurationCopyWith<$Res> {
  factory _$$MedicationDurationImplCopyWith(
    _$MedicationDurationImpl value,
    $Res Function(_$MedicationDurationImpl) then,
  ) = __$$MedicationDurationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime startDate, DateTime? endDate});
}

/// @nodoc
class __$$MedicationDurationImplCopyWithImpl<$Res>
    extends _$MedicationDurationCopyWithImpl<$Res, _$MedicationDurationImpl>
    implements _$$MedicationDurationImplCopyWith<$Res> {
  __$$MedicationDurationImplCopyWithImpl(
    _$MedicationDurationImpl _value,
    $Res Function(_$MedicationDurationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MedicationDuration
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? startDate = null, Object? endDate = freezed}) {
    return _then(
      _$MedicationDurationImpl(
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        endDate: freezed == endDate
            ? _value.endDate
            : endDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

class _$MedicationDurationImpl implements _MedicationDuration {
  const _$MedicationDurationImpl({required this.startDate, this.endDate});

  @override
  final DateTime startDate;
  @override
  final DateTime? endDate;

  @override
  String toString() {
    return 'MedicationDuration(startDate: $startDate, endDate: $endDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MedicationDurationImpl &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, startDate, endDate);

  /// Create a copy of MedicationDuration
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MedicationDurationImplCopyWith<_$MedicationDurationImpl> get copyWith =>
      __$$MedicationDurationImplCopyWithImpl<_$MedicationDurationImpl>(
        this,
        _$identity,
      );
}

abstract class _MedicationDuration implements MedicationDuration {
  const factory _MedicationDuration({
    required final DateTime startDate,
    final DateTime? endDate,
  }) = _$MedicationDurationImpl;

  @override
  DateTime get startDate;
  @override
  DateTime? get endDate;

  /// Create a copy of MedicationDuration
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MedicationDurationImplCopyWith<_$MedicationDurationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$MedicationStock {
  int get initial => throw _privateConstructorUsedError;
  int get perDose => throw _privateConstructorUsedError;
  int get current => throw _privateConstructorUsedError;
  int get minThreshold => throw _privateConstructorUsedError;
  DateTime get lastUpdated => throw _privateConstructorUsedError;

  /// Create a copy of MedicationStock
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MedicationStockCopyWith<MedicationStock> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MedicationStockCopyWith<$Res> {
  factory $MedicationStockCopyWith(
    MedicationStock value,
    $Res Function(MedicationStock) then,
  ) = _$MedicationStockCopyWithImpl<$Res, MedicationStock>;
  @useResult
  $Res call({
    int initial,
    int perDose,
    int current,
    int minThreshold,
    DateTime lastUpdated,
  });
}

/// @nodoc
class _$MedicationStockCopyWithImpl<$Res, $Val extends MedicationStock>
    implements $MedicationStockCopyWith<$Res> {
  _$MedicationStockCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MedicationStock
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? initial = null,
    Object? perDose = null,
    Object? current = null,
    Object? minThreshold = null,
    Object? lastUpdated = null,
  }) {
    return _then(
      _value.copyWith(
            initial: null == initial
                ? _value.initial
                : initial // ignore: cast_nullable_to_non_nullable
                      as int,
            perDose: null == perDose
                ? _value.perDose
                : perDose // ignore: cast_nullable_to_non_nullable
                      as int,
            current: null == current
                ? _value.current
                : current // ignore: cast_nullable_to_non_nullable
                      as int,
            minThreshold: null == minThreshold
                ? _value.minThreshold
                : minThreshold // ignore: cast_nullable_to_non_nullable
                      as int,
            lastUpdated: null == lastUpdated
                ? _value.lastUpdated
                : lastUpdated // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MedicationStockImplCopyWith<$Res>
    implements $MedicationStockCopyWith<$Res> {
  factory _$$MedicationStockImplCopyWith(
    _$MedicationStockImpl value,
    $Res Function(_$MedicationStockImpl) then,
  ) = __$$MedicationStockImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int initial,
    int perDose,
    int current,
    int minThreshold,
    DateTime lastUpdated,
  });
}

/// @nodoc
class __$$MedicationStockImplCopyWithImpl<$Res>
    extends _$MedicationStockCopyWithImpl<$Res, _$MedicationStockImpl>
    implements _$$MedicationStockImplCopyWith<$Res> {
  __$$MedicationStockImplCopyWithImpl(
    _$MedicationStockImpl _value,
    $Res Function(_$MedicationStockImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MedicationStock
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? initial = null,
    Object? perDose = null,
    Object? current = null,
    Object? minThreshold = null,
    Object? lastUpdated = null,
  }) {
    return _then(
      _$MedicationStockImpl(
        initial: null == initial
            ? _value.initial
            : initial // ignore: cast_nullable_to_non_nullable
                  as int,
        perDose: null == perDose
            ? _value.perDose
            : perDose // ignore: cast_nullable_to_non_nullable
                  as int,
        current: null == current
            ? _value.current
            : current // ignore: cast_nullable_to_non_nullable
                  as int,
        minThreshold: null == minThreshold
            ? _value.minThreshold
            : minThreshold // ignore: cast_nullable_to_non_nullable
                  as int,
        lastUpdated: null == lastUpdated
            ? _value.lastUpdated
            : lastUpdated // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$MedicationStockImpl implements _MedicationStock {
  const _$MedicationStockImpl({
    required this.initial,
    required this.perDose,
    required this.current,
    required this.minThreshold,
    required this.lastUpdated,
  });

  @override
  final int initial;
  @override
  final int perDose;
  @override
  final int current;
  @override
  final int minThreshold;
  @override
  final DateTime lastUpdated;

  @override
  String toString() {
    return 'MedicationStock(initial: $initial, perDose: $perDose, current: $current, minThreshold: $minThreshold, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MedicationStockImpl &&
            (identical(other.initial, initial) || other.initial == initial) &&
            (identical(other.perDose, perDose) || other.perDose == perDose) &&
            (identical(other.current, current) || other.current == current) &&
            (identical(other.minThreshold, minThreshold) ||
                other.minThreshold == minThreshold) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    initial,
    perDose,
    current,
    minThreshold,
    lastUpdated,
  );

  /// Create a copy of MedicationStock
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MedicationStockImplCopyWith<_$MedicationStockImpl> get copyWith =>
      __$$MedicationStockImplCopyWithImpl<_$MedicationStockImpl>(
        this,
        _$identity,
      );
}

abstract class _MedicationStock implements MedicationStock {
  const factory _MedicationStock({
    required final int initial,
    required final int perDose,
    required final int current,
    required final int minThreshold,
    required final DateTime lastUpdated,
  }) = _$MedicationStockImpl;

  @override
  int get initial;
  @override
  int get perDose;
  @override
  int get current;
  @override
  int get minThreshold;
  @override
  DateTime get lastUpdated;

  /// Create a copy of MedicationStock
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MedicationStockImplCopyWith<_$MedicationStockImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
