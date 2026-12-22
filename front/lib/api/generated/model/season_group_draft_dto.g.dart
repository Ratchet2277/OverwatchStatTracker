// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_group_draft_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeasonGroupDraftDto _$SeasonGroupDraftDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SeasonGroupDraftDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['seasons']);
      final val = SeasonGroupDraftDto(
        seasons: $checkedConvert(
          'seasons',
          (v) => (v as List<dynamic>)
              .map(
                (e) => SeasonModeDraftDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SeasonGroupDraftDtoToJson(
  SeasonGroupDraftDto instance,
) => <String, dynamic>{
  'seasons': instance.seasons.map((e) => e.toJson()).toList(),
};
