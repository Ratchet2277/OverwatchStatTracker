//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/series_item_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'series_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeriesDto {
  /// Returns a new [SeriesDto] instance.
  SeriesDto({required this.labels, required this.series});

  @JsonKey(name: r'labels', required: true, includeIfNull: false)
  final List<String> labels;

  @JsonKey(name: r'series', required: true, includeIfNull: false)
  final List<SeriesItemDto> series;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeriesDto && other.labels == labels && other.series == series;

  @override
  int get hashCode => labels.hashCode + series.hashCode;

  factory SeriesDto.fromJson(Map<String, dynamic> json) =>
      _$SeriesDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeriesDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
