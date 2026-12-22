//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'auth_config_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthConfigDto {
  /// Returns a new [AuthConfigDto] instance.
  AuthConfigDto({
    required this.localEnabled,

    required this.registrationEnabled,

    required this.oidcEnabled,

    required this.oidcDisplayName,
  });

  @JsonKey(name: r'localEnabled', required: true, includeIfNull: false)
  final bool localEnabled;

  @JsonKey(name: r'registrationEnabled', required: true, includeIfNull: false)
  final bool registrationEnabled;

  @JsonKey(name: r'oidcEnabled', required: true, includeIfNull: false)
  final bool oidcEnabled;

  @JsonKey(name: r'oidcDisplayName', required: true, includeIfNull: true)
  final String? oidcDisplayName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthConfigDto &&
          other.localEnabled == localEnabled &&
          other.registrationEnabled == registrationEnabled &&
          other.oidcEnabled == oidcEnabled &&
          other.oidcDisplayName == oidcDisplayName;

  @override
  int get hashCode =>
      localEnabled.hashCode +
      registrationEnabled.hashCode +
      oidcEnabled.hashCode +
      (oidcDisplayName == null ? 0 : oidcDisplayName.hashCode);

  factory AuthConfigDto.fromJson(Map<String, dynamic> json) =>
      _$AuthConfigDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AuthConfigDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
