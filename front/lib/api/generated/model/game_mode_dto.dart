//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/rank_system.dart';
import 'package:overwatch_tracker/api/generated/model/queue_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'game_mode_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GameModeDto {
  /// Returns a new [GameModeDto] instance.
  GameModeDto({
    required this.id,

    required this.slug,

    required this.name,

    required this.teamSize,

    required this.rankSystem,

    required this.allowedQueues,

    required this.displayOrder,

    required this.isActive,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final int id;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'teamSize', required: true, includeIfNull: false)
  final int teamSize;

  @JsonKey(
    name: r'rankSystem',
    required: true,
    includeIfNull: false,
    unknownEnumValue: RankSystem.unknownDefaultOpenApi,
  )
  final RankSystem rankSystem;

  @JsonKey(name: r'allowedQueues', required: true, includeIfNull: false)
  final List<QueueType> allowedQueues;

  @JsonKey(name: r'displayOrder', required: true, includeIfNull: false)
  final int displayOrder;

  @JsonKey(name: r'isActive', required: true, includeIfNull: false)
  final bool isActive;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameModeDto &&
          other.id == id &&
          other.slug == slug &&
          other.name == name &&
          other.teamSize == teamSize &&
          other.rankSystem == rankSystem &&
          other.allowedQueues == allowedQueues &&
          other.displayOrder == displayOrder &&
          other.isActive == isActive;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      name.hashCode +
      teamSize.hashCode +
      rankSystem.hashCode +
      allowedQueues.hashCode +
      displayOrder.hashCode +
      isActive.hashCode;

  factory GameModeDto.fromJson(Map<String, dynamic> json) =>
      _$GameModeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GameModeDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
