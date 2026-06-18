// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_status_dto.freezed.dart';
part 'task_status_dto.g.dart';

@freezed
abstract class TaskStatusDto with _$TaskStatusDto {
  const factory TaskStatusDto({
    required String id,
    @JsonKey(name: 'task_type') required String taskType,
    required String status,
    required int progress,
    @JsonKey(name: 'current_node') String? currentNode,
    @JsonKey(name: 'error_message') String? errorMessage,
  }) = _TaskStatusDto;

  factory TaskStatusDto.fromJson(Map<String, dynamic> json) =>
      _$TaskStatusDtoFromJson(json);
}
