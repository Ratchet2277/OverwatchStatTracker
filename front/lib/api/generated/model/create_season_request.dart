//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'create_season_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateSeasonRequest {
  /// Returns a new [CreateSeasonRequest] instance.
  CreateSeasonRequest({
    required this.modeId,

    required this.include,

    required this.heroIds,

    required this.mapIds,
  });

  @JsonKey(name: r'modeId', required: true, includeIfNull: false)
  final int modeId;

  @JsonKey(name: r'include', required: true, includeIfNull: false)
  final bool include;

  @JsonKey(name: r'heroIds', required: true, includeIfNull: false)
  final List<int> heroIds;

  @JsonKey(name: r'mapIds', required: true, includeIfNull: false)
  final List<int> mapIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateSeasonRequest &&
          other.modeId == modeId &&
          other.include == include &&
          other.heroIds == heroIds &&
          other.mapIds == mapIds;

  @override
  int get hashCode =>
      modeId.hashCode + include.hashCode + heroIds.hashCode + mapIds.hashCode;

  factory CreateSeasonRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSeasonRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateSeasonRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
