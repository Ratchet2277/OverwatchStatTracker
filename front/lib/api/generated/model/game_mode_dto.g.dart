// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_mode_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameModeDto _$GameModeDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'GameModeDto',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'slug',
        'name',
        'teamSize',
        'rankSystem',
        'allowedQueues',
        'displayOrder',
        'isActive',
      ],
    );
    final val = GameModeDto(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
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
      displayOrder: $checkedConvert('displayOrder', (v) => (v as num).toInt()),
      isActive: $checkedConvert('isActive', (v) => v as bool),
    );
    return val;
  },
);

Map<String, dynamic> _$GameModeDtoToJson(GameModeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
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
