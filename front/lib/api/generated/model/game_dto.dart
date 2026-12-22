//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/map_dto.dart';
import 'package:overwatch_tracker/api/generated/model/rank_dto.dart';
import 'package:overwatch_tracker/api/generated/model/hero_dto.dart';
import 'package:overwatch_tracker/api/generated/model/queue_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'game_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GameDto {
  /// Returns a new [GameDto] instance.
  GameDto({
    required this.id,

    required this.seasonId,

    required this.queue,

    required this.map,

    required this.heroes,

    required this.squadMembers,

    required this.allyScore,

    required this.enemyScore,

    required this.isPlacement,

    required this.playedAt,

    required this.rank,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final int id;

  @JsonKey(name: r'seasonId', required: true, includeIfNull: false)
  final int seasonId;

  @JsonKey(
    name: r'queue',
    required: true,
    includeIfNull: false,
    unknownEnumValue: QueueType.unknownDefaultOpenApi,
  )
  final QueueType queue;

  @JsonKey(name: r'map', required: true, includeIfNull: false)
  final MapDto map;

  @JsonKey(name: r'heroes', required: true, includeIfNull: false)
  final List<HeroDto> heroes;

  @JsonKey(name: r'squadMembers', required: true, includeIfNull: false)
  final List<String> squadMembers;

  @JsonKey(name: r'allyScore', required: true, includeIfNull: false)
  final int allyScore;

  @JsonKey(name: r'enemyScore', required: true, includeIfNull: false)
  final int enemyScore;

  @JsonKey(name: r'isPlacement', required: true, includeIfNull: false)
  final bool isPlacement;

  @JsonKey(name: r'playedAt', required: true, includeIfNull: false)
  final DateTime playedAt;

  @JsonKey(name: r'rank', required: true, includeIfNull: false)
  final RankDto rank;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameDto &&
          other.id == id &&
          other.seasonId == seasonId &&
          other.queue == queue &&
          other.map == map &&
          other.heroes == heroes &&
          other.squadMembers == squadMembers &&
          other.allyScore == allyScore &&
          other.enemyScore == enemyScore &&
          other.isPlacement == isPlacement &&
          other.playedAt == playedAt &&
          other.rank == rank;

  @override
  int get hashCode =>
      id.hashCode +
      seasonId.hashCode +
      queue.hashCode +
      map.hashCode +
      heroes.hashCode +
      squadMembers.hashCode +
      allyScore.hashCode +
      enemyScore.hashCode +
      isPlacement.hashCode +
      playedAt.hashCode +
      rank.hashCode;

  factory GameDto.fromJson(Map<String, dynamic> json) =>
      _$GameDtoFromJson(json);

  Map<String, dynamic> toJson() => _$GameDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
