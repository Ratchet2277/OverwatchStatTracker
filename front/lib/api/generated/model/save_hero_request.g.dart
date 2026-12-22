// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_hero_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveHeroRequest _$SaveHeroRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SaveHeroRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'slug',
          'name',
          'role',
          'subRole',
          'imageUrl',
          'attachToSeasonIds',
        ],
      );
      final val = SaveHeroRequest(
        slug: $checkedConvert('slug', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$RoleEnumMap,
            v,
            unknownValue: Role.unknownDefaultOpenApi,
          ),
        ),
        subRole: $checkedConvert('subRole', (v) => v as String?),
        imageUrl: $checkedConvert('imageUrl', (v) => v as String?),
        attachToSeasonIds: $checkedConvert(
          'attachToSeasonIds',
          (v) => (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SaveHeroRequestToJson(SaveHeroRequest instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'name': instance.name,
      'role': _$RoleEnumMap[instance.role]!,
      'subRole': instance.subRole,
      'imageUrl': instance.imageUrl,
      'attachToSeasonIds': instance.attachToSeasonIds,
    };

const _$RoleEnumMap = {
  Role.damage: 'Damage',
  Role.support: 'Support',
  Role.tank: 'Tank',
  Role.unknownDefaultOpenApi: 'unknown_default_open_api',
};
