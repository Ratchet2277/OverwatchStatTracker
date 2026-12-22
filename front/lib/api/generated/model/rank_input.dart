//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'rank_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RankInput {
  /// Returns a new [RankInput] instance.
  RankInput({
    required this.tier,

    required this.division,

    required this.progress,
  });

  @JsonKey(name: r'tier', required: true, includeIfNull: false)
  final int tier;

  @JsonKey(name: r'division', required: true, includeIfNull: false)
  final int division;

  @JsonKey(name: r'progress', required: true, includeIfNull: false)
  final int progress;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RankInput &&
          other.tier == tier &&
          other.division == division &&
          other.progress == progress;

  @override
  int get hashCode => tier.hashCode + division.hashCode + progress.hashCode;

  factory RankInput.fromJson(Map<String, dynamic> json) =>
      _$RankInputFromJson(json);

  Map<String, dynamic> toJson() => _$RankInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
