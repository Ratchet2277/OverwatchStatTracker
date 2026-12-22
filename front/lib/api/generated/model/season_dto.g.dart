// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeasonDto _$SeasonDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SeasonDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'seasonGroupId',
      'gameModeId',
      'gameModeSlug',
      'gameModeName',
      'seasonGroupName',
      'number',
      'startDate',
      'endDate',
      'heroPool',
      'mapPool',
    ],
  );
  final val = SeasonDto(
    id: $checkedConvert('id', (v) => (v as num).toInt()),
    seasonGroupId: $checkedConvert('seasonGroupId', (v) => (v as num).toInt()),
    gameModeId: $checkedConvert('gameModeId', (v) => (v as num).toInt()),
    gameModeSlug: $checkedConvert('gameModeSlug', (v) => v as String),
    gameModeName: $checkedConvert('gameModeName', (v) => v as String),
    seasonGroupName: $checkedConvert('seasonGroupName', (v) => v as String),
    number: $checkedConvert('number', (v) => (v as num).toInt()),
    startDate: $checkedConvert('startDate', (v) => DateTime.parse(v as String)),
    endDate: $checkedConvert(
      'endDate',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    heroPool: $checkedConvert(
      'heroPool',
      (v) => (v as List<dynamic>)
          .map((e) => HeroDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    mapPool: $checkedConvert(
      'mapPool',
      (v) => (v as List<dynamic>)
          .map((e) => MapDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SeasonDtoToJson(SeasonDto instance) => <String, dynamic>{
  'id': instance.id,
  'seasonGroupId': instance.seasonGroupId,
  'gameModeId': instance.gameModeId,
  'gameModeSlug': instance.gameModeSlug,
  'gameModeName': instance.gameModeName,
  'seasonGroupName': instance.seasonGroupName,
  'number': instance.number,
  'startDate': instance.startDate.toIso8601String(),
  'endDate': instance.endDate?.toIso8601String(),
  'heroPool': instance.heroPool.map((e) => e.toJson()).toList(),
  'mapPool': instance.mapPool.map((e) => e.toJson()).toList(),
};
