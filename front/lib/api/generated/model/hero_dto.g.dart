// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hero_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HeroDto _$HeroDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'HeroDto',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['id', 'slug', 'name', 'role', 'subRole', 'imageUrl'],
    );
    final val = HeroDto(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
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
    );
    return val;
  },
);

Map<String, dynamic> _$HeroDtoToJson(HeroDto instance) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'name': instance.name,
  'role': _$RoleEnumMap[instance.role]!,
  'subRole': instance.subRole,
  'imageUrl': instance.imageUrl,
};

const _$RoleEnumMap = {
  Role.damage: 'Damage',
  Role.support: 'Support',
  Role.tank: 'Tank',
  Role.unknownDefaultOpenApi: 'unknown_default_open_api',
};
