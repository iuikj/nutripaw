// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_status_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskStatusDto {

 String get id;@JsonKey(name: 'task_type') String get taskType; String get status; int get progress;@JsonKey(name: 'current_node') String? get currentNode;@JsonKey(name: 'error_message') String? get errorMessage;
/// Create a copy of TaskStatusDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskStatusDtoCopyWith<TaskStatusDto> get copyWith => _$TaskStatusDtoCopyWithImpl<TaskStatusDto>(this as TaskStatusDto, _$identity);

  /// Serializes this TaskStatusDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskStatusDto&&(identical(other.id, id) || other.id == id)&&(identical(other.taskType, taskType) || other.taskType == taskType)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.currentNode, currentNode) || other.currentNode == currentNode)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,taskType,status,progress,currentNode,errorMessage);

@override
String toString() {
  return 'TaskStatusDto(id: $id, taskType: $taskType, status: $status, progress: $progress, currentNode: $currentNode, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $TaskStatusDtoCopyWith<$Res>  {
  factory $TaskStatusDtoCopyWith(TaskStatusDto value, $Res Function(TaskStatusDto) _then) = _$TaskStatusDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'task_type') String taskType, String status, int progress,@JsonKey(name: 'current_node') String? currentNode,@JsonKey(name: 'error_message') String? errorMessage
});




}
/// @nodoc
class _$TaskStatusDtoCopyWithImpl<$Res>
    implements $TaskStatusDtoCopyWith<$Res> {
  _$TaskStatusDtoCopyWithImpl(this._self, this._then);

  final TaskStatusDto _self;
  final $Res Function(TaskStatusDto) _then;

/// Create a copy of TaskStatusDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? taskType = null,Object? status = null,Object? progress = null,Object? currentNode = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskType: null == taskType ? _self.taskType : taskType // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,currentNode: freezed == currentNode ? _self.currentNode : currentNode // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskStatusDto].
extension TaskStatusDtoPatterns on TaskStatusDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskStatusDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskStatusDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskStatusDto value)  $default,){
final _that = this;
switch (_that) {
case _TaskStatusDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskStatusDto value)?  $default,){
final _that = this;
switch (_that) {
case _TaskStatusDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'task_type')  String taskType,  String status,  int progress, @JsonKey(name: 'current_node')  String? currentNode, @JsonKey(name: 'error_message')  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskStatusDto() when $default != null:
return $default(_that.id,_that.taskType,_that.status,_that.progress,_that.currentNode,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'task_type')  String taskType,  String status,  int progress, @JsonKey(name: 'current_node')  String? currentNode, @JsonKey(name: 'error_message')  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _TaskStatusDto():
return $default(_that.id,_that.taskType,_that.status,_that.progress,_that.currentNode,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'task_type')  String taskType,  String status,  int progress, @JsonKey(name: 'current_node')  String? currentNode, @JsonKey(name: 'error_message')  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _TaskStatusDto() when $default != null:
return $default(_that.id,_that.taskType,_that.status,_that.progress,_that.currentNode,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskStatusDto implements TaskStatusDto {
  const _TaskStatusDto({required this.id, @JsonKey(name: 'task_type') required this.taskType, required this.status, required this.progress, @JsonKey(name: 'current_node') this.currentNode, @JsonKey(name: 'error_message') this.errorMessage});
  factory _TaskStatusDto.fromJson(Map<String, dynamic> json) => _$TaskStatusDtoFromJson(json);

@override final  String id;
@override@JsonKey(name: 'task_type') final  String taskType;
@override final  String status;
@override final  int progress;
@override@JsonKey(name: 'current_node') final  String? currentNode;
@override@JsonKey(name: 'error_message') final  String? errorMessage;

/// Create a copy of TaskStatusDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskStatusDtoCopyWith<_TaskStatusDto> get copyWith => __$TaskStatusDtoCopyWithImpl<_TaskStatusDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskStatusDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskStatusDto&&(identical(other.id, id) || other.id == id)&&(identical(other.taskType, taskType) || other.taskType == taskType)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.currentNode, currentNode) || other.currentNode == currentNode)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,taskType,status,progress,currentNode,errorMessage);

@override
String toString() {
  return 'TaskStatusDto(id: $id, taskType: $taskType, status: $status, progress: $progress, currentNode: $currentNode, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$TaskStatusDtoCopyWith<$Res> implements $TaskStatusDtoCopyWith<$Res> {
  factory _$TaskStatusDtoCopyWith(_TaskStatusDto value, $Res Function(_TaskStatusDto) _then) = __$TaskStatusDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'task_type') String taskType, String status, int progress,@JsonKey(name: 'current_node') String? currentNode,@JsonKey(name: 'error_message') String? errorMessage
});




}
/// @nodoc
class __$TaskStatusDtoCopyWithImpl<$Res>
    implements _$TaskStatusDtoCopyWith<$Res> {
  __$TaskStatusDtoCopyWithImpl(this._self, this._then);

  final _TaskStatusDto _self;
  final $Res Function(_TaskStatusDto) _then;

/// Create a copy of TaskStatusDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? taskType = null,Object? status = null,Object? progress = null,Object? currentNode = freezed,Object? errorMessage = freezed,}) {
  return _then(_TaskStatusDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskType: null == taskType ? _self.taskType : taskType // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,currentNode: freezed == currentNode ? _self.currentNode : currentNode // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
