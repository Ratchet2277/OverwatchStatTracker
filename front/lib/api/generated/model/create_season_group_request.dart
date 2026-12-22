//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/create_season_request.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_season_group_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateSeasonGroupRequest {
  /// Returns a new [CreateSeasonGroupRequest] instance.
  CreateSeasonGroupRequest({
    required this.name,

    required this.number,

    required this.startDate,

    required this.endDate,

    required this.seasons,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'startDate', required: true, includeIfNull: false)
  final DateTime startDate;

  @JsonKey(name: r'endDate', required: true, includeIfNull: true)
  final DateTime? endDate;

  @JsonKey(name: r'seasons', required: true, includeIfNull: false)
  final List<CreateSeasonRequest> seasons;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateSeasonGroupRequest &&
          other.name == name &&
          other.number == number &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.seasons == seasons;

  @override
  int get hashCode =>
      name.hashCode +
      number.hashCode +
      startDate.hashCode +
      (endDate == null ? 0 : endDate.hashCode) +
      seasons.hashCode;

  factory CreateSeasonGroupRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSeasonGroupRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateSeasonGroupRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
