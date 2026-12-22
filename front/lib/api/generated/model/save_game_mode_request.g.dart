// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_game_mode_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveGameModeRequest _$SaveGameModeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaveGameModeRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'slug',
          'name',
          'teamSize',
          'rankSystem',
          'allowedQueues',
          'displayOrder',
          'isActive',
        ],
      );
      final val = SaveGameModeRequest(
        slug: $checkedConvert('slug', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        teamSize: $checkedConvert('teamSize', (v) => (v as num).toInt()),
        rankSystem: $checkedConvert(
          'rankSystem',
          (v) => $enumDecode(
            _$RankSystemEnumMap,
            v,
            unknownValue: RankSystem.unknownDefaultOpenApi,
          ),
        ),
        allowedQueues: $checkedConvert(
          'allowedQueues',
          (v) => (v as List<dynamic>)
              .map((e) => $enumDecode(_$QueueTypeEnumMap, e))
              .toList(),
        ),
        displayOrder: $checkedConvert(
          'displayOrder',
          (v) => (v as num).toInt(),
        ),
        isActive: $checkedConvert('isActive', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SaveGameModeRequestToJson(
  SaveGameModeRequest instance,
) => <String, dynamic>{
  'slug': instance.slug,
  'name': instance.name,
  'teamSize': instance.teamSize,
  'rankSystem': _$RankSystemEnumMap[instance.rankSystem]!,
  'allowedQueues': instance.allowedQueues
      .map((e) => _$QueueTypeEnumMap[e]!)
      .toList(),
  'displayOrder': instance.displayOrder,
  'isActive': instance.isActive,
};

const _$RankSystemEnumMap = {
  RankSystem.standard: 'Standard',
  RankSystem.stadium: 'Stadium',
  RankSystem.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$QueueTypeEnumMap = {
  QueueType.tank: 'Tank',
  QueueType.damage: 'Damage',
  QueueType.support: 'Support',
  QueueType.open: 'Open',
  QueueType.unknownDefaultOpenApi: 'unknown_default_open_api',
};
