// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_map_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveMapRequest _$SaveMapRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaveMapRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'slug',
          'name',
          'type',
          'imageUrl',
          'attachToSeasonIds',
        ],
      );
      final val = SaveMapRequest(
        slug: $checkedConvert('slug', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$MapTypeEnumMap,
            v,
            unknownValue: MapType.unknownDefaultOpenApi,
          ),
        ),
        imageUrl: $checkedConvert('imageUrl', (v) => v as String?),
        attachToSeasonIds: $checkedConvert(
          'attachToSeasonIds',
          (v) => (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaveMapRequestToJson(SaveMapRequest instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'name': instance.name,
      'type': _$MapTypeEnumMap[instance.type]!,
      'imageUrl': instance.imageUrl,
      'attachToSeasonIds': instance.attachToSeasonIds,
    };

const _$MapTypeEnumMap = {
  MapType.control: 'Control',
  MapType.escort: 'Escort',
  MapType.hybrid: 'Hybrid',
  MapType.push: 'Push',
  MapType.flashpoint: 'Flashpoint',
  MapType.clash: 'Clash',
  MapType.payloadRace: 'PayloadRace',
  MapType.unknownDefaultOpenApi: 'unknown_default_open_api',
};
