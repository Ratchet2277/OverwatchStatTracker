//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/role.dart';
import 'package:json_annotation/json_annotation.dart';

part 'save_hero_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SaveHeroRequest {
  /// Returns a new [SaveHeroRequest] instance.
  SaveHeroRequest({
    required this.slug,

    required this.name,

    required this.role,

    required this.subRole,

    required this.imageUrl,

    required this.attachToSeasonIds,
  });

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

  @JsonKey(name: r'attachToSeasonIds', required: true, includeIfNull: true)
  final List<int>? attachToSeasonIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaveHeroRequest &&
          other.slug == slug &&
          other.name == name &&
          other.role == role &&
          other.subRole == subRole &&
          other.imageUrl == imageUrl &&
          other.attachToSeasonIds == attachToSeasonIds;

  @override
  int get hashCode =>
      slug.hashCode +
      name.hashCode +
      role.hashCode +
      (subRole == null ? 0 : subRole.hashCode) +
      (imageUrl == null ? 0 : imageUrl.hashCode) +
      (attachToSeasonIds == null ? 0 : attachToSeasonIds.hashCode);

  factory SaveHeroRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveHeroRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SaveHeroRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
