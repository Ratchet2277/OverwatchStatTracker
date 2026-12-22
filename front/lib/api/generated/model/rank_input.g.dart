// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rank_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RankInput _$RankInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RankInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['tier', 'division', 'progress']);
      final val = RankInput(
        tier: $checkedConvert('tier', (v) => (v as num).toInt()),
        division: $checkedConvert('division', (v) => (v as num).toInt()),
        progress: $checkedConvert('progress', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$RankInputToJson(RankInput instance) => <String, dynamic>{
  'tier': instance.tier,
  'division': instance.division,
  'progress': instance.progress,
};
