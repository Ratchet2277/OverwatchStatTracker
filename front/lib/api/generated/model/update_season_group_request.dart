//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_season_group_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateSeasonGroupRequest {
  /// Returns a new [UpdateSeasonGroupRequest] instance.
  UpdateSeasonGroupRequest({
    required this.name,

    required this.number,

    required this.startDate,

    required this.endDate,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'startDate', required: true, includeIfNull: false)
  final DateTime startDate;

  @JsonKey(name: r'endDate', required: true, includeIfNull: true)
  final DateTime? endDate;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateSeasonGroupRequest &&
          other.name == name &&
          other.number == number &&
          other.startDate == startDate &&
          other.endDate == endDate;

  @override
  int get hashCode =>
      name.hashCode +
      number.hashCode +
      startDate.hashCode +
      (endDate == null ? 0 : endDate.hashCode);

  factory UpdateSeasonGroupRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateSeasonGroupRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateSeasonGroupRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
