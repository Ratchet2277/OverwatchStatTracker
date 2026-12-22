//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'series_item_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeriesItemDto {
  /// Returns a new [SeriesItemDto] instance.
  SeriesItemDto({required this.name, required this.values});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'values', required: true, includeIfNull: false)
  final List<double> values;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeriesItemDto && other.name == name && other.values == values;

  @override
  int get hashCode => name.hashCode + values.hashCode;

  factory SeriesItemDto.fromJson(Map<String, dynamic> json) =>
      _$SeriesItemDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeriesItemDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
