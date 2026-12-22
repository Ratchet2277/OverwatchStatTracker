//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/map_dto.dart';
import 'package:overwatch_tracker/api/generated/model/hero_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'season_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeasonDto {
  /// Returns a new [SeasonDto] instance.
  SeasonDto({
    required this.id,

    required this.seasonGroupId,

    required this.gameModeId,

    required this.gameModeSlug,

    required this.gameModeName,

    required this.seasonGroupName,

    required this.number,

    required this.startDate,

    required this.endDate,

    required this.heroPool,

    required this.mapPool,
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

  @JsonKey(name: r'heroPool', required: true, includeIfNull: false)
  final List<HeroDto> heroPool;

  @JsonKey(name: r'mapPool', required: true, includeIfNull: false)
  final List<MapDto> mapPool;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeasonDto &&
          other.id == id &&
          other.seasonGroupId == seasonGroupId &&
          other.gameModeId == gameModeId &&
          other.gameModeSlug == gameModeSlug &&
          other.gameModeName == gameModeName &&
          other.seasonGroupName == seasonGroupName &&
          other.number == number &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.heroPool == heroPool &&
          other.mapPool == mapPool;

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
      (endDate == null ? 0 : endDate.hashCode) +
      heroPool.hashCode +
      mapPool.hashCode;

  factory SeasonDto.fromJson(Map<String, dynamic> json) =>
      _$SeasonDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeasonDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
