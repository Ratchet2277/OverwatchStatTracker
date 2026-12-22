//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'rank_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RankDto {
  /// Returns a new [RankDto] instance.
  RankDto({
    required this.tier,

    required this.division,

    required this.progress,

    required this.score,
  });

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final int tier;

  @JsonKey(name: r'division', required: true, includeIfNull: false)
  final int division;

  @JsonKey(name: r'progress', required: true, includeIfNull: false)
  final int progress;

  @JsonKey(name: r'score', required: true, includeIfNull: false)
  final int score;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankDto &&
          other.tier == tier &&
          other.division == division &&
          other.progress == progress &&
          other.score == score;

  @override
  int get hashCode =>
      tier.hashCode + division.hashCode + progress.hashCode + score.hashCode;

  factory RankDto.fromJson(Map<String, dynamic> json) =>
      _$RankDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RankDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
