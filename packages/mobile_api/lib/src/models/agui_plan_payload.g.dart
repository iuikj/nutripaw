// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agui_plan_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AguiPlanPayload _$AguiPlanPayloadFromJson(Map<String, dynamic> json) =>
    _AguiPlanPayload(
      petId: json['pet_id'] as String?,
      petType: json['pet_type'] as String?,
      petBreed: json['pet_breed'] as String?,
      petAge: (json['pet_age'] as num?)?.toInt(),
      petWeight: (json['pet_weight'] as num?)?.toDouble(),
      healthStatus: json['health_status'] as String?,
      specialRequirements: json['special_requirements'] as String?,
      extra:
          json['extra'] as Map<String, dynamic>? ?? const <String, Object?>{},
    );

Map<String, dynamic> _$AguiPlanPayloadToJson(_AguiPlanPayload instance) =>
    <String, dynamic>{
      'pet_id': instance.petId,
      'pet_type': instance.petType,
      'pet_breed': instance.petBreed,
      'pet_age': instance.petAge,
      'pet_weight': instance.petWeight,
      'health_status': instance.healthStatus,
      'special_requirements': instance.specialRequirements,
      'extra': instance.extra,
    };
