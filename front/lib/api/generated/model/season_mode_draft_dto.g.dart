// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_mode_draft_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeasonModeDraftDto _$SeasonModeDraftDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SeasonModeDraftDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'modeId',
          'modeSlug',
          'modeName',
          'include',
          'heroIds',
          'mapIds',
        ],
      );
      final val = SeasonModeDraftDto(
        modeId: $checkedConvert('modeId', (v) => (v as num).toInt()),
        modeSlug: $checkedConvert('modeSlug', (v) => v as String),
        modeName: $checkedConvert('modeName', (v) => v as String),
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

Map<String, dynamic> _$SeasonModeDraftDtoToJson(SeasonModeDraftDto instance) =>
    <String, dynamic>{
      'modeId': instance.modeId,
      'modeSlug': instance.modeSlug,
      'modeName': instance.modeName,
      'include': instance.include,
      'heroIds': instance.heroIds,
      'mapIds': instance.mapIds,
    };
