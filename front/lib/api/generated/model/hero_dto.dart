//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'hero_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HeroDto {
  /// Returns a new [HeroDto] instance.
  HeroDto({
    required this.id,

    required this.slug,

    required this.name,

    required this.role,

    required this.subRole,

    required this.imageUrl,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final int id;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(
    name: r'role',
    required: true,
    includeIfNull: false,
    unknownEnumValue: Role.unknownDefaultOpenApi,
  )
  final Role role;

  @JsonKey(name: r'subRole', required: true, includeIfNull: true)
  final String? subRole;

  @JsonKey(name: r'imageUrl', required: true, includeIfNull: true)
  final String? imageUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HeroDto &&
          other.id == id &&
          other.slug == slug &&
          other.name == name &&
          other.role == role &&
          other.subRole == subRole &&
          other.imageUrl == imageUrl;

  @override
  int get hashCode =>
      id.hashCode +
      slug.hashCode +
      name.hashCode +
      role.hashCode +
      (subRole == null ? 0 : subRole.hashCode) +
      (imageUrl == null ? 0 : imageUrl.hashCode);

  factory HeroDto.fromJson(Map<String, dynamic> json) =>
      _$HeroDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HeroDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
