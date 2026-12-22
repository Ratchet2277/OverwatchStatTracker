//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'update_season_pools_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateSeasonPoolsRequest {
  /// Returns a new [UpdateSeasonPoolsRequest] instance.
  UpdateSeasonPoolsRequest({required this.heroIds, required this.mapIds});

  @JsonKey(name: r'heroIds', required: true, includeIfNull: false)
  final List<int> heroIds;

  @JsonKey(name: r'mapIds', required: true, includeIfNull: false)
  final List<int> mapIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateSeasonPoolsRequest &&
          other.heroIds == heroIds &&
          other.mapIds == mapIds;

  @override
  int get hashCode => heroIds.hashCode + mapIds.hashCode;

  factory UpdateSeasonPoolsRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateSeasonPoolsRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateSeasonPoolsRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
