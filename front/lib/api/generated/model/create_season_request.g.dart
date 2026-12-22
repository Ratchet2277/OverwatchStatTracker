// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_season_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateSeasonRequest _$CreateSeasonRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateSeasonRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['modeId', 'include', 'heroIds', 'mapIds'],
      );
      final val = CreateSeasonRequest(
        modeId: $checkedConvert('modeId', (v) => (v as num).toInt()),
        include: $checkedConvert('include', (v) => v as bool),
        heroIds: $checkedConvert(
          'heroIds',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
        mapIds: $checkedConvert(
          'mapIds',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateSeasonRequestToJson(
  CreateSeasonRequest instance,
) => <String, dynamic>{
  'modeId': instance.modeId,
  'include': instance.include,
  'heroIds': instance.heroIds,
  'mapIds': instance.mapIds,
};
