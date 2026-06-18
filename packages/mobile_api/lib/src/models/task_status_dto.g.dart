// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_status_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskStatusDtoImpl _$$TaskStatusDtoImplFromJson(Map<String, dynamic> json) =>
    _$TaskStatusDtoImpl(
      id: json['id'] as String,
      taskType: json['task_type'] as String,
      status: json['status'] as String,
      progress: (json['progress'] as num).toInt(),
      currentNode: json['current_node'] as String?,
      errorMessage: json['error_message'] as String?,
    );

Map<String, dynamic> _$$TaskStatusDtoImplToJson(_$TaskStatusDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'task_type': instance.taskType,
      'status': instance.status,
      'progress': instance.progress,
      'current_node': instance.currentNode,
      'error_message': instance.errorMessage,
    };
