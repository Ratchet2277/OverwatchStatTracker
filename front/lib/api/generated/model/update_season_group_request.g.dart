// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_season_group_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateSeasonGroupRequest _$UpdateSeasonGroupRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateSeasonGroupRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'number', 'startDate', 'endDate'],
  );
  final val = UpdateSeasonGroupRequest(
    name: $checkedConvert('name', (v) => v as String),
    number: $checkedConvert('number', (v) => (v as num).toInt()),
    startDate: $checkedConvert('startDate', (v) => DateTime.parse(v as String)),
    endDate: $checkedConvert(
      'endDate',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$UpdateSeasonGroupRequestToJson(
  UpdateSeasonGroupRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'number': instance.number,
  'startDate': instance.startDate.toIso8601String(),
  'endDate': instance.endDate?.toIso8601String(),
};
