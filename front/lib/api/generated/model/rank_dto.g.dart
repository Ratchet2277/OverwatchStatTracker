// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rank_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RankDto _$RankDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RankDto', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['tier', 'division', 'progress', 'score'],
      );
      final val = RankDto(
        tier: $checkedConvert('tier', (v) => (v as num).toInt()),
        division: $checkedConvert('division', (v) => (v as num).toInt()),
        progress: $checkedConvert('progress', (v) => (v as num).toInt()),
        score: $checkedConvert('score', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$RankDtoToJson(RankDto instance) => <String, dynamic>{
  'tier': instance.tier,
  'division': instance.division,
  'progress': instance.progress,
  'score': instance.score,
};
