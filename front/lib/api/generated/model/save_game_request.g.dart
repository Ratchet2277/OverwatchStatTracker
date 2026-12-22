// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_game_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveGameRequest _$SaveGameRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaveGameRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'seasonId',
          'queue',
          'mapId',
          'heroIds',
          'squadMembers',
          'allyScore',
          'enemyScore',
          'isPlacement',
          'playedAt',
          'rank',
        ],
      );
      final val = SaveGameRequest(
        seasonId: $checkedConvert('seasonId', (v) => (v as num).toInt()),
        queue: $checkedConvert(
          'queue',
          (v) => $enumDecode(
            _$QueueTypeEnumMap,
            v,
            unknownValue: QueueType.unknownDefaultOpenApi,
          ),
        ),
        mapId: $checkedConvert('mapId', (v) => (v as num).toInt()),
        heroIds: $checkedConvert(
          'heroIds',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
        squadMembers: $checkedConvert(
          'squadMembers',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        allyScore: $checkedConvert('allyScore', (v) => (v as num).toInt()),
        enemyScore: $checkedConvert('enemyScore', (v) => (v as num).toInt()),
        isPlacement: $checkedConvert('isPlacement', (v) => v as bool),
        playedAt: $checkedConvert(
          'playedAt',
          (v) => DateTime.parse(v as String),
        ),
        rank: $checkedConvert(
          'rank',
          (v) => RankInput.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaveGameRequestToJson(SaveGameRequest instance) =>
    <String, dynamic>{
      'seasonId': instance.seasonId,
      'queue': _$QueueTypeEnumMap[instance.queue]!,
      'mapId': instance.mapId,
      'heroIds': instance.heroIds,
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
