// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameDto _$GameDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'GameDto',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'seasonId',
        'queue',
        'map',
        'heroes',
        'squadMembers',
        'allyScore',
        'enemyScore',
        'isPlacement',
        'playedAt',
        'rank',
      ],
    );
    final val = GameDto(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      seasonId: $checkedConvert('seasonId', (v) => (v as num).toInt()),
      queue: $checkedConvert(
        'queue',
        (v) => $enumDecode(
          _$QueueTypeEnumMap,
          v,
          unknownValue: QueueType.unknownDefaultOpenApi,
        ),
      ),
      map: $checkedConvert(
        'map',
        (v) => MapDto.fromJson(v as Map<String, dynamic>),
      ),
      heroes: $checkedConvert(
        'heroes',
        (v) => (v as List<dynamic>)
            .map((e) => HeroDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      squadMembers: $checkedConvert(
        'squadMembers',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      allyScore: $checkedConvert('allyScore', (v) => (v as num).toInt()),
      enemyScore: $checkedConvert('enemyScore', (v) => (v as num).toInt()),
      isPlacement: $checkedConvert('isPlacement', (v) => v as bool),
      playedAt: $checkedConvert('playedAt', (v) => DateTime.parse(v as String)),
      rank: $checkedConvert(
        'rank',
        (v) => RankDto.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$GameDtoToJson(GameDto instance) => <String, dynamic>{
  'id': instance.id,
  'seasonId': instance.seasonId,
  'queue': _$QueueTypeEnumMap[instance.queue]!,
  'map': instance.map.toJson(),
  'heroes': instance.heroes.map((e) => e.toJson()).toList(),
  'squadMembers': instance.squadMembers,
  'allyScore': instance.allyScore,
  'enemyScore': instance.enemyScore,
  'isPlacement': instance.isPlacement,
  'playedAt': instance.playedAt.toIso8601String(),
  'rank': instance.rank.toJson(),
};

const _$QueueTypeEnumMap = {
  QueueType.tank: 'Tank',
  QueueType.damage: 'Damage',
  QueueType.support: 'Support',
  QueueType.open: 'Open',
  QueueType.unknownDefaultOpenApi: 'unknown_default_open_api',
};
