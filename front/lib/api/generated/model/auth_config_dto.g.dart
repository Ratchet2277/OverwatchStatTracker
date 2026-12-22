// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_config_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthConfigDto _$AuthConfigDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuthConfigDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'localEnabled',
          'registrationEnabled',
          'oidcEnabled',
          'oidcDisplayName',
        ],
      );
      final val = AuthConfigDto(
        localEnabled: $checkedConvert('localEnabled', (v) => v as bool),
        registrationEnabled: $checkedConvert(
          'registrationEnabled',
          (v) => v as bool,
        ),
        oidcEnabled: $checkedConvert('oidcEnabled', (v) => v as bool),
        oidcDisplayName: $checkedConvert(
          'oidcDisplayName',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$AuthConfigDtoToJson(AuthConfigDto instance) =>
    <String, dynamic>{
      'localEnabled': instance.localEnabled,
      'registrationEnabled': instance.registrationEnabled,
      'oidcEnabled': instance.oidcEnabled,
      'oidcDisplayName': instance.oidcDisplayName,
    };
