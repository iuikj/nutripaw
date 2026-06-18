// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_status_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

TaskStatusDto _$TaskStatusDtoFromJson(Map<String, dynamic> json) {
  return _TaskStatusDto.fromJson(json);
}

/// @nodoc
mixin _$TaskStatusDto {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'task_type')
  String get taskType => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  int get progress => throw _privateConstructorUsedError;
  @JsonKey(name: 'current_node')
  String? get currentNode => throw _privateConstructorUsedError;
  @JsonKey(name: 'error_message')
  String? get errorMessage => throw _privateConstructorUsedError;

  /// Serializes this TaskStatusDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskStatusDtoCopyWith<TaskStatusDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskStatusDtoCopyWith<$Res> {
  factory $TaskStatusDtoCopyWith(
    TaskStatusDto value,
    $Res Function(TaskStatusDto) then,
  ) = _$TaskStatusDtoCopyWithImpl<$Res, TaskStatusDto>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'task_type') String taskType,
    String status,
    int progress,
    @JsonKey(name: 'current_node') String? currentNode,
    @JsonKey(name: 'error_message') String? errorMessage,
  });
}

/// @nodoc
class _$TaskStatusDtoCopyWithImpl<$Res, $Val extends TaskStatusDto>
    implements $TaskStatusDtoCopyWith<$Res> {
  _$TaskStatusDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? taskType = null,
    Object? status = null,
    Object? progress = null,
    Object? currentNode = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            taskType: null == taskType
                ? _value.taskType
                : taskType // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            progress: null == progress
                ? _value.progress
                : progress // ignore: cast_nullable_to_non_nullable
                      as int,
            currentNode: freezed == currentNode
                ? _value.currentNode
                : currentNode // ignore: cast_nullable_to_non_nullable
                      as String?,
            errorMessage: freezed == errorMessage
                ? _value.errorMessage
                : errorMessage // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskStatusDtoImplCopyWith<$Res>
    implements $TaskStatusDtoCopyWith<$Res> {
  factory _$$TaskStatusDtoImplCopyWith(
    _$TaskStatusDtoImpl value,
    $Res Function(_$TaskStatusDtoImpl) then,
  ) = __$$TaskStatusDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'task_type') String taskType,
    String status,
    int progress,
    @JsonKey(name: 'current_node') String? currentNode,
    @JsonKey(name: 'error_message') String? errorMessage,
  });
}

/// @nodoc
class __$$TaskStatusDtoImplCopyWithImpl<$Res>
    extends _$TaskStatusDtoCopyWithImpl<$Res, _$TaskStatusDtoImpl>
    implements _$$TaskStatusDtoImplCopyWith<$Res> {
  __$$TaskStatusDtoImplCopyWithImpl(
    _$TaskStatusDtoImpl _value,
    $Res Function(_$TaskStatusDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? taskType = null,
    Object? status = null,
    Object? progress = null,
    Object? currentNode = freezed,
    Object? errorMessage = freezed,
  }) {
    return _then(
      _$TaskStatusDtoImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        taskType: null == taskType
            ? _value.taskType
            : taskType // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        progress: null == progress
            ? _value.progress
            : progress // ignore: cast_nullable_to_non_nullable
                  as int,
        currentNode: freezed == currentNode
            ? _value.currentNode
            : currentNode // ignore: cast_nullable_to_non_nullable
                  as String?,
        errorMessage: freezed == errorMessage
            ? _value.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskStatusDtoImpl implements _TaskStatusDto {
  const _$TaskStatusDtoImpl({
    required this.id,
    @JsonKey(name: 'task_type') required this.taskType,
    required this.status,
    required this.progress,
    @JsonKey(name: 'current_node') this.currentNode,
    @JsonKey(name: 'error_message') this.errorMessage,
  });

  factory _$TaskStatusDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskStatusDtoImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'task_type')
  final String taskType;
  @override
  final String status;
  @override
  final int progress;
  @override
  @JsonKey(name: 'current_node')
  final String? currentNode;
  @override
  @JsonKey(name: 'error_message')
  final String? errorMessage;

  @override
  String toString() {
    return 'TaskStatusDto(id: $id, taskType: $taskType, status: $status, progress: $progress, currentNode: $currentNode, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskStatusDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.taskType, taskType) ||
                other.taskType == taskType) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.currentNode, currentNode) ||
                other.currentNode == currentNode) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    taskType,
    status,
    progress,
    currentNode,
    errorMessage,
  );

  /// Create a copy of TaskStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskStatusDtoImplCopyWith<_$TaskStatusDtoImpl> get copyWith =>
      __$$TaskStatusDtoImplCopyWithImpl<_$TaskStatusDtoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskStatusDtoImplToJson(this);
  }
}

abstract class _TaskStatusDto implements TaskStatusDto {
  const factory _TaskStatusDto({
    required final String id,
    @JsonKey(name: 'task_type') required final String taskType,
    required final String status,
    required final int progress,
    @JsonKey(name: 'current_node') final String? currentNode,
    @JsonKey(name: 'error_message') final String? errorMessage,
  }) = _$TaskStatusDtoImpl;

  factory _TaskStatusDto.fromJson(Map<String, dynamic> json) =
      _$TaskStatusDtoImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'task_type')
  String get taskType;
  @override
  String get status;
  @override
  int get progress;
  @override
  @JsonKey(name: 'current_node')
  String? get currentNode;
  @override
  @JsonKey(name: 'error_message')
  String? get errorMessage;

  /// Create a copy of TaskStatusDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskStatusDtoImplCopyWith<_$TaskStatusDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
