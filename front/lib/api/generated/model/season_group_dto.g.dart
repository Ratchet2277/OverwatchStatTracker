// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'season_group_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeasonGroupDto _$SeasonGroupDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SeasonGroupDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'number',
          'startDate',
          'endDate',
          'seasons',
        ],
      );
      final val = SeasonGroupDto(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        startDate: $checkedConvert(
          'startDate',
          (v) => DateTime.parse(v as String),
        ),
        endDate: $checkedConvert(
          'endDate',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        seasons: $checkedConvert(
          'seasons',
          (v) => (v as List<dynamic>)
              .map((e) => SeasonSummaryDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SeasonGroupDtoToJson(SeasonGroupDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'number': instance.number,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate?.toIso8601String(),
      'seasons': instance.seasons.map((e) => e.toJson()).toList(),
    };
