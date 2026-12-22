//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/map_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_map_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveMapRequest {
  /// Returns a new [SaveMapRequest] instance.
  SaveMapRequest({
    required this.slug,

    required this.name,

    required this.type,

    required this.imageUrl,

    required this.attachToSeasonIds,
  });

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: MapType.unknownDefaultOpenApi,
  )
  final MapType type;

  @JsonKey(name: r'imageUrl', required: true, includeIfNull: true)
  final String? imageUrl;

  @JsonKey(name: r'attachToSeasonIds', required: true, includeIfNull: true)
  final List<int>? attachToSeasonIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveMapRequest &&
          other.slug == slug &&
          other.name == name &&
          other.type == type &&
          other.imageUrl == imageUrl &&
          other.attachToSeasonIds == attachToSeasonIds;

  @override
  int get hashCode =>
      slug.hashCode +
      name.hashCode +
      type.hashCode +
      (imageUrl == null ? 0 : imageUrl.hashCode) +
      (attachToSeasonIds == null ? 0 : attachToSeasonIds.hashCode);

  factory SaveMapRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveMapRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveMapRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
