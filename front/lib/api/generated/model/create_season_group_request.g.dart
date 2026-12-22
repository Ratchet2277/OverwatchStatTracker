// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_season_group_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateSeasonGroupRequest _$CreateSeasonGroupRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateSeasonGroupRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'number', 'startDate', 'endDate', 'seasons'],
  );
  final val = CreateSeasonGroupRequest(
    name: $checkedConvert('name', (v) => v as String),
    number: $checkedConvert('number', (v) => (v as num).toInt()),
    startDate: $checkedConvert('startDate', (v) => DateTime.parse(v as String)),
    endDate: $checkedConvert(
      'endDate',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    seasons: $checkedConvert(
      'seasons',
      (v) => (v as List<dynamic>)
          .map((e) => CreateSeasonRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CreateSeasonGroupRequestToJson(
  CreateSeasonGroupRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'number': instance.number,
  'startDate': instance.startDate.toIso8601String(),
  'endDate': instance.endDate?.toIso8601String(),
  'seasons': instance.seasons.map((e) => e.toJson()).toList(),
};
