//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/season_summary_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'season_group_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeasonGroupDto {
  /// Returns a new [SeasonGroupDto] instance.
  SeasonGroupDto({
    required this.id,

    required this.name,

    required this.number,

    required this.startDate,

    required this.endDate,

    required this.seasons,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final int id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'startDate', required: true, includeIfNull: false)
  final DateTime startDate;

  @JsonKey(name: r'endDate', required: true, includeIfNull: true)
  final DateTime? endDate;

  @JsonKey(name: r'seasons', required: true, includeIfNull: false)
  final List<SeasonSummaryDto> seasons;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeasonGroupDto &&
          other.id == id &&
          other.name == name &&
          other.number == number &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.seasons == seasons;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      number.hashCode +
      startDate.hashCode +
      (endDate == null ? 0 : endDate.hashCode) +
      seasons.hashCode;

  factory SeasonGroupDto.fromJson(Map<String, dynamic> json) =>
      _$SeasonGroupDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeasonGroupDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
