// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_result_of_game_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PagedResultOfGameDto _$PagedResultOfGameDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PagedResultOfGameDto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'totalCount', 'page', 'pageSize'],
  );
  final val = PagedResultOfGameDto(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => GameDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    totalCount: $checkedConvert('totalCount', (v) => (v as num).toInt()),
    page: $checkedConvert('page', (v) => (v as num).toInt()),
    pageSize: $checkedConvert('pageSize', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$PagedResultOfGameDtoToJson(
  PagedResultOfGameDto instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'totalCount': instance.totalCount,
  'page': instance.page,
  'pageSize': instance.pageSize,
};
