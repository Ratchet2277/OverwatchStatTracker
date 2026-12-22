// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_summary_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeasonSummaryDto _$SeasonSummaryDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SeasonSummaryDto', json, ($checkedConvert) {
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
    ],
  );
  final val = SeasonSummaryDto(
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
  );
  return val;
});

Map<String, dynamic> _$SeasonSummaryDtoToJson(SeasonSummaryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'seasonGroupId': instance.seasonGroupId,
      'gameModeId': instance.gameModeId,
      'gameModeSlug': instance.gameModeSlug,
      'gameModeName': instance.gameModeName,
      'seasonGroupName': instance.seasonGroupName,
      'number': instance.number,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
    };
