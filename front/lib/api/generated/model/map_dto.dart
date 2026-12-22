//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/map_type.dart';
import 'package:json_annotation/json_annotation.dart';

part 'map_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MapDto {
  /// Returns a new [MapDto] instance.
  MapDto({
    required this.id,

    required this.slug,

    required this.name,

    required this.type,

    required this.imageUrl,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final int id;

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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapDto &&
          other.id == id &&
          other.slug == slug &&
          other.name == name &&
          other.type == type &&
          other.imageUrl == imageUrl;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      name.hashCode +
      type.hashCode +
      (imageUrl == null ? 0 : imageUrl.hashCode);

  factory MapDto.fromJson(Map<String, dynamic> json) => _$MapDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MapDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
