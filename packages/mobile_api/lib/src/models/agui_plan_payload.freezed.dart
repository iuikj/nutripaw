// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agui_plan_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

AguiPlanPayload _$AguiPlanPayloadFromJson(Map<String, dynamic> json) {
  return _AguiPlanPayload.fromJson(json);
}

/// @nodoc
mixin _$AguiPlanPayload {
  @JsonKey(name: 'pet_id')
  String? get petId => throw _privateConstructorUsedError;
  @JsonKey(name: 'pet_type')
  String? get petType => throw _privateConstructorUsedError;
  @JsonKey(name: 'pet_breed')
  String? get petBreed => throw _privateConstructorUsedError;
  @JsonKey(name: 'pet_age')
  int? get petAge => throw _privateConstructorUsedError;
  @JsonKey(name: 'pet_weight')
  double? get petWeight => throw _privateConstructorUsedError;
  @JsonKey(name: 'health_status')
  String? get healthStatus => throw _privateConstructorUsedError;
  @JsonKey(name: 'special_requirements')
  String? get specialRequirements => throw _privateConstructorUsedError;
  @JsonKey(name: 'extra')
  Map<String, Object?> get extra => throw _privateConstructorUsedError;

  /// Serializes this AguiPlanPayload to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AguiPlanPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AguiPlanPayloadCopyWith<AguiPlanPayload> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AguiPlanPayloadCopyWith<$Res> {
  factory $AguiPlanPayloadCopyWith(
    AguiPlanPayload value,
    $Res Function(AguiPlanPayload) then,
  ) = _$AguiPlanPayloadCopyWithImpl<$Res, AguiPlanPayload>;
  @useResult
  $Res call({
    @JsonKey(name: 'pet_id') String? petId,
    @JsonKey(name: 'pet_type') String? petType,
    @JsonKey(name: 'pet_breed') String? petBreed,
    @JsonKey(name: 'pet_age') int? petAge,
    @JsonKey(name: 'pet_weight') double? petWeight,
    @JsonKey(name: 'health_status') String? healthStatus,
    @JsonKey(name: 'special_requirements') String? specialRequirements,
    @JsonKey(name: 'extra') Map<String, Object?> extra,
  });
}

/// @nodoc
class _$AguiPlanPayloadCopyWithImpl<$Res, $Val extends AguiPlanPayload>
    implements $AguiPlanPayloadCopyWith<$Res> {
  _$AguiPlanPayloadCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AguiPlanPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? petId = freezed,
    Object? petType = freezed,
    Object? petBreed = freezed,
    Object? petAge = freezed,
    Object? petWeight = freezed,
    Object? healthStatus = freezed,
    Object? specialRequirements = freezed,
    Object? extra = null,
  }) {
    return _then(
      _value.copyWith(
            petId: freezed == petId
                ? _value.petId
                : petId // ignore: cast_nullable_to_non_nullable
                      as String?,
            petType: freezed == petType
                ? _value.petType
                : petType // ignore: cast_nullable_to_non_nullable
                      as String?,
            petBreed: freezed == petBreed
                ? _value.petBreed
                : petBreed // ignore: cast_nullable_to_non_nullable
                      as String?,
            petAge: freezed == petAge
                ? _value.petAge
                : petAge // ignore: cast_nullable_to_non_nullable
                      as int?,
            petWeight: freezed == petWeight
                ? _value.petWeight
                : petWeight // ignore: cast_nullable_to_non_nullable
                      as double?,
            healthStatus: freezed == healthStatus
                ? _value.healthStatus
                : healthStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            specialRequirements: freezed == specialRequirements
                ? _value.specialRequirements
                : specialRequirements // ignore: cast_nullable_to_non_nullable
                      as String?,
            extra: null == extra
                ? _value.extra
                : extra // ignore: cast_nullable_to_non_nullable
                      as Map<String, Object?>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AguiPlanPayloadImplCopyWith<$Res>
    implements $AguiPlanPayloadCopyWith<$Res> {
  factory _$$AguiPlanPayloadImplCopyWith(
    _$AguiPlanPayloadImpl value,
    $Res Function(_$AguiPlanPayloadImpl) then,
  ) = __$$AguiPlanPayloadImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'pet_id') String? petId,
    @JsonKey(name: 'pet_type') String? petType,
    @JsonKey(name: 'pet_breed') String? petBreed,
    @JsonKey(name: 'pet_age') int? petAge,
    @JsonKey(name: 'pet_weight') double? petWeight,
    @JsonKey(name: 'health_status') String? healthStatus,
    @JsonKey(name: 'special_requirements') String? specialRequirements,
    @JsonKey(name: 'extra') Map<String, Object?> extra,
  });
}

/// @nodoc
class __$$AguiPlanPayloadImplCopyWithImpl<$Res>
    extends _$AguiPlanPayloadCopyWithImpl<$Res, _$AguiPlanPayloadImpl>
    implements _$$AguiPlanPayloadImplCopyWith<$Res> {
  __$$AguiPlanPayloadImplCopyWithImpl(
    _$AguiPlanPayloadImpl _value,
    $Res Function(_$AguiPlanPayloadImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AguiPlanPayload
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? petId = freezed,
    Object? petType = freezed,
    Object? petBreed = freezed,
    Object? petAge = freezed,
    Object? petWeight = freezed,
    Object? healthStatus = freezed,
    Object? specialRequirements = freezed,
    Object? extra = null,
  }) {
    return _then(
      _$AguiPlanPayloadImpl(
        petId: freezed == petId
            ? _value.petId
            : petId // ignore: cast_nullable_to_non_nullable
                  as String?,
        petType: freezed == petType
            ? _value.petType
            : petType // ignore: cast_nullable_to_non_nullable
                  as String?,
        petBreed: freezed == petBreed
            ? _value.petBreed
            : petBreed // ignore: cast_nullable_to_non_nullable
                  as String?,
        petAge: freezed == petAge
            ? _value.petAge
            : petAge // ignore: cast_nullable_to_non_nullable
                  as int?,
        petWeight: freezed == petWeight
            ? _value.petWeight
            : petWeight // ignore: cast_nullable_to_non_nullable
                  as double?,
        healthStatus: freezed == healthStatus
            ? _value.healthStatus
            : healthStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        specialRequirements: freezed == specialRequirements
            ? _value.specialRequirements
            : specialRequirements // ignore: cast_nullable_to_non_nullable
                  as String?,
        extra: null == extra
            ? _value._extra
            : extra // ignore: cast_nullable_to_non_nullable
                  as Map<String, Object?>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AguiPlanPayloadImpl implements _AguiPlanPayload {
  const _$AguiPlanPayloadImpl({
    @JsonKey(name: 'pet_id') this.petId,
    @JsonKey(name: 'pet_type') this.petType,
    @JsonKey(name: 'pet_breed') this.petBreed,
    @JsonKey(name: 'pet_age') this.petAge,
    @JsonKey(name: 'pet_weight') this.petWeight,
    @JsonKey(name: 'health_status') this.healthStatus,
    @JsonKey(name: 'special_requirements') this.specialRequirements,
    @JsonKey(name: 'extra')
    final Map<String, Object?> extra = const <String, Object?>{},
  }) : _extra = extra;

  factory _$AguiPlanPayloadImpl.fromJson(Map<String, dynamic> json) =>
      _$$AguiPlanPayloadImplFromJson(json);

  @override
  @JsonKey(name: 'pet_id')
  final String? petId;
  @override
  @JsonKey(name: 'pet_type')
  final String? petType;
  @override
  @JsonKey(name: 'pet_breed')
  final String? petBreed;
  @override
  @JsonKey(name: 'pet_age')
  final int? petAge;
  @override
  @JsonKey(name: 'pet_weight')
  final double? petWeight;
  @override
  @JsonKey(name: 'health_status')
  final String? healthStatus;
  @override
  @JsonKey(name: 'special_requirements')
  final String? specialRequirements;
  final Map<String, Object?> _extra;
  @override
  @JsonKey(name: 'extra')
  Map<String, Object?> get extra {
    if (_extra is EqualUnmodifiableMapView) return _extra;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_extra);
  }

  @override
  String toString() {
    return 'AguiPlanPayload(petId: $petId, petType: $petType, petBreed: $petBreed, petAge: $petAge, petWeight: $petWeight, healthStatus: $healthStatus, specialRequirements: $specialRequirements, extra: $extra)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AguiPlanPayloadImpl &&
            (identical(other.petId, petId) || other.petId == petId) &&
            (identical(other.petType, petType) || other.petType == petType) &&
            (identical(other.petBreed, petBreed) ||
                other.petBreed == petBreed) &&
            (identical(other.petAge, petAge) || other.petAge == petAge) &&
            (identical(other.petWeight, petWeight) ||
                other.petWeight == petWeight) &&
            (identical(other.healthStatus, healthStatus) ||
                other.healthStatus == healthStatus) &&
            (identical(other.specialRequirements, specialRequirements) ||
                other.specialRequirements == specialRequirements) &&
            const DeepCollectionEquality().equals(other._extra, _extra));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    petId,
    petType,
    petBreed,
    petAge,
    petWeight,
    healthStatus,
    specialRequirements,
    const DeepCollectionEquality().hash(_extra),
  );

  /// Create a copy of AguiPlanPayload
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AguiPlanPayloadImplCopyWith<_$AguiPlanPayloadImpl> get copyWith =>
      __$$AguiPlanPayloadImplCopyWithImpl<_$AguiPlanPayloadImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AguiPlanPayloadImplToJson(this);
  }
}

abstract class _AguiPlanPayload implements AguiPlanPayload {
  const factory _AguiPlanPayload({
    @JsonKey(name: 'pet_id') final String? petId,
    @JsonKey(name: 'pet_type') final String? petType,
    @JsonKey(name: 'pet_breed') final String? petBreed,
    @JsonKey(name: 'pet_age') final int? petAge,
    @JsonKey(name: 'pet_weight') final double? petWeight,
    @JsonKey(name: 'health_status') final String? healthStatus,
    @JsonKey(name: 'special_requirements') final String? specialRequirements,
    @JsonKey(name: 'extra') final Map<String, Object?> extra,
  }) = _$AguiPlanPayloadImpl;

  factory _AguiPlanPayload.fromJson(Map<String, dynamic> json) =
      _$AguiPlanPayloadImpl.fromJson;

  @override
  @JsonKey(name: 'pet_id')
  String? get petId;
  @override
  @JsonKey(name: 'pet_type')
  String? get petType;
  @override
  @JsonKey(name: 'pet_breed')
  String? get petBreed;
  @override
  @JsonKey(name: 'pet_age')
  int? get petAge;
  @override
  @JsonKey(name: 'pet_weight')
  double? get petWeight;
  @override
  @JsonKey(name: 'health_status')
  String? get healthStatus;
  @override
  @JsonKey(name: 'special_requirements')
  String? get specialRequirements;
  @override
  @JsonKey(name: 'extra')
  Map<String, Object?> get extra;

  /// Create a copy of AguiPlanPayload
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AguiPlanPayloadImplCopyWith<_$AguiPlanPayloadImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
