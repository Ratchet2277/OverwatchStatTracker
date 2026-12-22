//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/rank_input.dart';
import 'package:overwatch_tracker/api/generated/model/queue_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_game_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveGameRequest {
  /// Returns a new [SaveGameRequest] instance.
  SaveGameRequest({
    required this.seasonId,

    required this.queue,

    required this.mapId,

    required this.heroIds,

    required this.squadMembers,

    required this.allyScore,

    required this.enemyScore,

    required this.isPlacement,

    required this.playedAt,

    required this.rank,
  });

  @JsonKey(name: r'seasonId', required: true, includeIfNull: false)
  final int seasonId;

  @JsonKey(
    name: r'queue',
    required: true,
    includeIfNull: false,
    unknownEnumValue: QueueType.unknownDefaultOpenApi,
  )
  final QueueType queue;

  @JsonKey(name: r'mapId', required: true, includeIfNull: false)
  final int mapId;

  @JsonKey(name: r'heroIds', required: true, includeIfNull: false)
  final List<int> heroIds;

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
  final RankInput rank;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveGameRequest &&
          other.seasonId == seasonId &&
          other.queue == queue &&
          other.mapId == mapId &&
          other.heroIds == heroIds &&
          other.squadMembers == squadMembers &&
          other.allyScore == allyScore &&
          other.enemyScore == enemyScore &&
          other.isPlacement == isPlacement &&
          other.playedAt == playedAt &&
          other.rank == rank;

  @override
  int get hashCode =>
      seasonId.hashCode +
      queue.hashCode +
      mapId.hashCode +
      heroIds.hashCode +
      squadMembers.hashCode +
      allyScore.hashCode +
      enemyScore.hashCode +
      isPlacement.hashCode +
      playedAt.hashCode +
      rank.hashCode;

  factory SaveGameRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveGameRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveGameRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
