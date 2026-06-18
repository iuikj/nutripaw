// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'agui_plan_payload.freezed.dart';
part 'agui_plan_payload.g.dart';

@freezed
abstract class AguiPlanPayload with _$AguiPlanPayload {
  const factory AguiPlanPayload({
    @JsonKey(name: 'pet_id') String? petId,
    @JsonKey(name: 'pet_type') String? petType,
    @JsonKey(name: 'pet_breed') String? petBreed,
    @JsonKey(name: 'pet_age') int? petAge,
    @JsonKey(name: 'pet_weight') double? petWeight,
    @JsonKey(name: 'health_status') String? healthStatus,
    @JsonKey(name: 'special_requirements') String? specialRequirements,
    @Default(<String, Object?>{})
    @JsonKey(name: 'extra')
    Map<String, Object?> extra,
  }) = _AguiPlanPayload;

  factory AguiPlanPayload.fromJson(Map<String, dynamic> json) =>
      _$AguiPlanPayloadFromJson(json);
}
