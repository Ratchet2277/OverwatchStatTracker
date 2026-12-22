// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'series_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeriesDto _$SeriesDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SeriesDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['labels', 'series']);
      final val = SeriesDto(
        labels: $checkedConvert(
          'labels',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        series: $checkedConvert(
          'series',
          (v) => (v as List<dynamic>)
              .map((e) => SeriesItemDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SeriesDtoToJson(SeriesDto instance) => <String, dynamic>{
  'labels': instance.labels,
  'series': instance.series.map((e) => e.toJson()).toList(),
};
