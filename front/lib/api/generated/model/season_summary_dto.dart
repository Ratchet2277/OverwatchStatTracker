//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'season_summary_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeasonSummaryDto {
  /// Returns a new [SeasonSummaryDto] instance.
  SeasonSummaryDto({
    required this.id,

    required this.seasonGroupId,

    required this.gameModeId,

    required this.gameModeSlug,

    required this.gameModeName,

    required this.seasonGroupName,

    required this.number,

    required this.startDate,

    required this.endDate,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final int id;

  @JsonKey(name: r'seasonGroupId', required: true, includeIfNull: false)
  final int seasonGroupId;

  @JsonKey(name: r'gameModeId', required: true, includeIfNull: false)
  final int gameModeId;

  @JsonKey(name: r'gameModeSlug', required: true, includeIfNull: false)
  final String gameModeSlug;

  @JsonKey(name: r'gameModeName', required: true, includeIfNull: false)
  final String gameModeName;

  @JsonKey(name: r'seasonGroupName', required: true, includeIfNull: false)
  final String seasonGroupName;

  @JsonKey(name: r'number', required: true, includeIfNull: false)
  final int number;

  @JsonKey(name: r'startDate', required: true, includeIfNull: false)
  final DateTime startDate;

  @JsonKey(name: r'endDate', required: true, includeIfNull: true)
  final DateTime? endDate;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeasonSummaryDto &&
          other.id == id &&
          other.seasonGroupId == seasonGroupId &&
          other.gameModeId == gameModeId &&
          other.gameModeSlug == gameModeSlug &&
          other.gameModeName == gameModeName &&
          other.seasonGroupName == seasonGroupName &&
          other.number == number &&
          other.startDate == startDate &&
          other.endDate == endDate;

  @override
  int get hashCode =>
      id.hashCode +
      seasonGroupId.hashCode +
      gameModeId.hashCode +
      gameModeSlug.hashCode +
      gameModeName.hashCode +
      seasonGroupName.hashCode +
      number.hashCode +
      startDate.hashCode +
      (endDate == null ? 0 : endDate.hashCode);

  factory SeasonSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$SeasonSummaryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeasonSummaryDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
