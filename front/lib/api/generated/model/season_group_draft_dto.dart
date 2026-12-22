//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/season_mode_draft_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'season_group_draft_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeasonGroupDraftDto {
  /// Returns a new [SeasonGroupDraftDto] instance.
  SeasonGroupDraftDto({required this.seasons});

  @JsonKey(name: r'seasons', required: true, includeIfNull: false)
  final List<SeasonModeDraftDto> seasons;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeasonGroupDraftDto && other.seasons == seasons;

  @override
  int get hashCode => seasons.hashCode;

  factory SeasonGroupDraftDto.fromJson(Map<String, dynamic> json) =>
      _$SeasonGroupDraftDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeasonGroupDraftDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
