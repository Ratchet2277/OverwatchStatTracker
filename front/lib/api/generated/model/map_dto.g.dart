// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MapDto _$MapDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MapDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'slug', 'name', 'type', 'imageUrl'],
      );
      final val = MapDto(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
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
      );
      return val;
    });

Map<String, dynamic> _$MapDtoToJson(MapDto instance) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'name': instance.name,
  'type': _$MapTypeEnumMap[instance.type]!,
  'imageUrl': instance.imageUrl,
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
