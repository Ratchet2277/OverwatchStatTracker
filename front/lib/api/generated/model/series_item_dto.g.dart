// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'series_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeriesItemDto _$SeriesItemDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SeriesItemDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'values']);
      final val = SeriesItemDto(
        name: $checkedConvert('name', (v) => v as String),
        values: $checkedConvert(
          'values',
          (v) =>
              (v as List<dynamic>).map((e) => (e as num).toDouble()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SeriesItemDtoToJson(SeriesItemDto instance) =>
    <String, dynamic>{'name': instance.name, 'values': instance.values};
