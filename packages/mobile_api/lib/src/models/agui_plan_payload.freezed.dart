// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agui_plan_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AguiPlanPayload {

@JsonKey(name: 'pet_id') String? get petId;@JsonKey(name: 'pet_type') String? get petType;@JsonKey(name: 'pet_breed') String? get petBreed;@JsonKey(name: 'pet_age') int? get petAge;@JsonKey(name: 'pet_weight') double? get petWeight;@JsonKey(name: 'health_status') String? get healthStatus;@JsonKey(name: 'special_requirements') String? get specialRequirements;@JsonKey(name: 'extra') Map<String, Object?> get extra;
/// Create a copy of AguiPlanPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AguiPlanPayloadCopyWith<AguiPlanPayload> get copyWith => _$AguiPlanPayloadCopyWithImpl<AguiPlanPayload>(this as AguiPlanPayload, _$identity);

  /// Serializes this AguiPlanPayload to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AguiPlanPayload&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.petType, petType) || other.petType == petType)&&(identical(other.petBreed, petBreed) || other.petBreed == petBreed)&&(identical(other.petAge, petAge) || other.petAge == petAge)&&(identical(other.petWeight, petWeight) || other.petWeight == petWeight)&&(identical(other.healthStatus, healthStatus) || other.healthStatus == healthStatus)&&(identical(other.specialRequirements, specialRequirements) || other.specialRequirements == specialRequirements)&&const DeepCollectionEquality().equals(other.extra, extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,petId,petType,petBreed,petAge,petWeight,healthStatus,specialRequirements,const DeepCollectionEquality().hash(extra));

@override
String toString() {
  return 'AguiPlanPayload(petId: $petId, petType: $petType, petBreed: $petBreed, petAge: $petAge, petWeight: $petWeight, healthStatus: $healthStatus, specialRequirements: $specialRequirements, extra: $extra)';
}


}

/// @nodoc
abstract mixin class $AguiPlanPayloadCopyWith<$Res>  {
  factory $AguiPlanPayloadCopyWith(AguiPlanPayload value, $Res Function(AguiPlanPayload) _then) = _$AguiPlanPayloadCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'pet_id') String? petId,@JsonKey(name: 'pet_type') String? petType,@JsonKey(name: 'pet_breed') String? petBreed,@JsonKey(name: 'pet_age') int? petAge,@JsonKey(name: 'pet_weight') double? petWeight,@JsonKey(name: 'health_status') String? healthStatus,@JsonKey(name: 'special_requirements') String? specialRequirements,@JsonKey(name: 'extra') Map<String, Object?> extra
});




}
/// @nodoc
class _$AguiPlanPayloadCopyWithImpl<$Res>
    implements $AguiPlanPayloadCopyWith<$Res> {
  _$AguiPlanPayloadCopyWithImpl(this._self, this._then);

  final AguiPlanPayload _self;
  final $Res Function(AguiPlanPayload) _then;

/// Create a copy of AguiPlanPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? petId = freezed,Object? petType = freezed,Object? petBreed = freezed,Object? petAge = freezed,Object? petWeight = freezed,Object? healthStatus = freezed,Object? specialRequirements = freezed,Object? extra = null,}) {
  return _then(_self.copyWith(
petId: freezed == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String?,petType: freezed == petType ? _self.petType : petType // ignore: cast_nullable_to_non_nullable
as String?,petBreed: freezed == petBreed ? _self.petBreed : petBreed // ignore: cast_nullable_to_non_nullable
as String?,petAge: freezed == petAge ? _self.petAge : petAge // ignore: cast_nullable_to_non_nullable
as int?,petWeight: freezed == petWeight ? _self.petWeight : petWeight // ignore: cast_nullable_to_non_nullable
as double?,healthStatus: freezed == healthStatus ? _self.healthStatus : healthStatus // ignore: cast_nullable_to_non_nullable
as String?,specialRequirements: freezed == specialRequirements ? _self.specialRequirements : specialRequirements // ignore: cast_nullable_to_non_nullable
as String?,extra: null == extra ? _self.extra : extra // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [AguiPlanPayload].
extension AguiPlanPayloadPatterns on AguiPlanPayload {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AguiPlanPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AguiPlanPayload() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AguiPlanPayload value)  $default,){
final _that = this;
switch (_that) {
case _AguiPlanPayload():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AguiPlanPayload value)?  $default,){
final _that = this;
switch (_that) {
case _AguiPlanPayload() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'pet_id')  String? petId, @JsonKey(name: 'pet_type')  String? petType, @JsonKey(name: 'pet_breed')  String? petBreed, @JsonKey(name: 'pet_age')  int? petAge, @JsonKey(name: 'pet_weight')  double? petWeight, @JsonKey(name: 'health_status')  String? healthStatus, @JsonKey(name: 'special_requirements')  String? specialRequirements, @JsonKey(name: 'extra')  Map<String, Object?> extra)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AguiPlanPayload() when $default != null:
return $default(_that.petId,_that.petType,_that.petBreed,_that.petAge,_that.petWeight,_that.healthStatus,_that.specialRequirements,_that.extra);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'pet_id')  String? petId, @JsonKey(name: 'pet_type')  String? petType, @JsonKey(name: 'pet_breed')  String? petBreed, @JsonKey(name: 'pet_age')  int? petAge, @JsonKey(name: 'pet_weight')  double? petWeight, @JsonKey(name: 'health_status')  String? healthStatus, @JsonKey(name: 'special_requirements')  String? specialRequirements, @JsonKey(name: 'extra')  Map<String, Object?> extra)  $default,) {final _that = this;
switch (_that) {
case _AguiPlanPayload():
return $default(_that.petId,_that.petType,_that.petBreed,_that.petAge,_that.petWeight,_that.healthStatus,_that.specialRequirements,_that.extra);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'pet_id')  String? petId, @JsonKey(name: 'pet_type')  String? petType, @JsonKey(name: 'pet_breed')  String? petBreed, @JsonKey(name: 'pet_age')  int? petAge, @JsonKey(name: 'pet_weight')  double? petWeight, @JsonKey(name: 'health_status')  String? healthStatus, @JsonKey(name: 'special_requirements')  String? specialRequirements, @JsonKey(name: 'extra')  Map<String, Object?> extra)?  $default,) {final _that = this;
switch (_that) {
case _AguiPlanPayload() when $default != null:
return $default(_that.petId,_that.petType,_that.petBreed,_that.petAge,_that.petWeight,_that.healthStatus,_that.specialRequirements,_that.extra);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AguiPlanPayload implements AguiPlanPayload {
  const _AguiPlanPayload({@JsonKey(name: 'pet_id') this.petId, @JsonKey(name: 'pet_type') this.petType, @JsonKey(name: 'pet_breed') this.petBreed, @JsonKey(name: 'pet_age') this.petAge, @JsonKey(name: 'pet_weight') this.petWeight, @JsonKey(name: 'health_status') this.healthStatus, @JsonKey(name: 'special_requirements') this.specialRequirements, @JsonKey(name: 'extra') final  Map<String, Object?> extra = const <String, Object?>{}}): _extra = extra;
  factory _AguiPlanPayload.fromJson(Map<String, dynamic> json) => _$AguiPlanPayloadFromJson(json);

@override@JsonKey(name: 'pet_id') final  String? petId;
@override@JsonKey(name: 'pet_type') final  String? petType;
@override@JsonKey(name: 'pet_breed') final  String? petBreed;
@override@JsonKey(name: 'pet_age') final  int? petAge;
@override@JsonKey(name: 'pet_weight') final  double? petWeight;
@override@JsonKey(name: 'health_status') final  String? healthStatus;
@override@JsonKey(name: 'special_requirements') final  String? specialRequirements;
 final  Map<String, Object?> _extra;
@override@JsonKey(name: 'extra') Map<String, Object?> get extra {
  if (_extra is EqualUnmodifiableMapView) return _extra;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_extra);
}


/// Create a copy of AguiPlanPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AguiPlanPayloadCopyWith<_AguiPlanPayload> get copyWith => __$AguiPlanPayloadCopyWithImpl<_AguiPlanPayload>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AguiPlanPayloadToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AguiPlanPayload&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.petType, petType) || other.petType == petType)&&(identical(other.petBreed, petBreed) || other.petBreed == petBreed)&&(identical(other.petAge, petAge) || other.petAge == petAge)&&(identical(other.petWeight, petWeight) || other.petWeight == petWeight)&&(identical(other.healthStatus, healthStatus) || other.healthStatus == healthStatus)&&(identical(other.specialRequirements, specialRequirements) || other.specialRequirements == specialRequirements)&&const DeepCollectionEquality().equals(other._extra, _extra));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,petId,petType,petBreed,petAge,petWeight,healthStatus,specialRequirements,const DeepCollectionEquality().hash(_extra));

@override
String toString() {
  return 'AguiPlanPayload(petId: $petId, petType: $petType, petBreed: $petBreed, petAge: $petAge, petWeight: $petWeight, healthStatus: $healthStatus, specialRequirements: $specialRequirements, extra: $extra)';
}


}

/// @nodoc
abstract mixin class _$AguiPlanPayloadCopyWith<$Res> implements $AguiPlanPayloadCopyWith<$Res> {
  factory _$AguiPlanPayloadCopyWith(_AguiPlanPayload value, $Res Function(_AguiPlanPayload) _then) = __$AguiPlanPayloadCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'pet_id') String? petId,@JsonKey(name: 'pet_type') String? petType,@JsonKey(name: 'pet_breed') String? petBreed,@JsonKey(name: 'pet_age') int? petAge,@JsonKey(name: 'pet_weight') double? petWeight,@JsonKey(name: 'health_status') String? healthStatus,@JsonKey(name: 'special_requirements') String? specialRequirements,@JsonKey(name: 'extra') Map<String, Object?> extra
});




}
/// @nodoc
class __$AguiPlanPayloadCopyWithImpl<$Res>
    implements _$AguiPlanPayloadCopyWith<$Res> {
  __$AguiPlanPayloadCopyWithImpl(this._self, this._then);

  final _AguiPlanPayload _self;
  final $Res Function(_AguiPlanPayload) _then;

/// Create a copy of AguiPlanPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? petId = freezed,Object? petType = freezed,Object? petBreed = freezed,Object? petAge = freezed,Object? petWeight = freezed,Object? healthStatus = freezed,Object? specialRequirements = freezed,Object? extra = null,}) {
  return _then(_AguiPlanPayload(
petId: freezed == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as String?,petType: freezed == petType ? _self.petType : petType // ignore: cast_nullable_to_non_nullable
as String?,petBreed: freezed == petBreed ? _self.petBreed : petBreed // ignore: cast_nullable_to_non_nullable
as String?,petAge: freezed == petAge ? _self.petAge : petAge // ignore: cast_nullable_to_non_nullable
as int?,petWeight: freezed == petWeight ? _self.petWeight : petWeight // ignore: cast_nullable_to_non_nullable
as double?,healthStatus: freezed == healthStatus ? _self.healthStatus : healthStatus // ignore: cast_nullable_to_non_nullable
as String?,specialRequirements: freezed == specialRequirements ? _self.specialRequirements : specialRequirements // ignore: cast_nullable_to_non_nullable
as String?,extra: null == extra ? _self._extra : extra // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}


}

// dart format on
