// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_season_pools_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateSeasonPoolsRequest _$UpdateSeasonPoolsRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateSeasonPoolsRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['heroIds', 'mapIds']);
  final val = UpdateSeasonPoolsRequest(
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

Map<String, dynamic> _$UpdateSeasonPoolsRequestToJson(
  UpdateSeasonPoolsRequest instance,
) => <String, dynamic>{'heroIds': instance.heroIds, 'mapIds': instance.mapIds};
