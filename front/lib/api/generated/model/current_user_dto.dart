//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'current_user_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CurrentUserDto {
  /// Returns a new [CurrentUserDto] instance.
  CurrentUserDto({
    required this.id,

    required this.email,

    required this.displayName,

    required this.roles,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'displayName', required: true, includeIfNull: true)
  final String? displayName;

  @JsonKey(name: r'roles', required: true, includeIfNull: false)
  final List<String> roles;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrentUserDto &&
          other.id == id &&
          other.email == email &&
          other.displayName == displayName &&
          other.roles == roles;

  @override
  int get hashCode =>
      id.hashCode +
      email.hashCode +
      (displayName == null ? 0 : displayName.hashCode) +
      roles.hashCode;

  factory CurrentUserDto.fromJson(Map<String, dynamic> json) =>
      _$CurrentUserDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CurrentUserDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
