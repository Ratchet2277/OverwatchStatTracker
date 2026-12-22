// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'average_progress_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AverageProgressDto _$AverageProgressDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AverageProgressDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['averageWin', 'averageLoss']);
  final val = AverageProgressDto(
    averageWin: $checkedConvert('averageWin', (v) => (v as num?)?.toDouble()),
    averageLoss: $checkedConvert('averageLoss', (v) => (v as num?)?.toDouble()),
  );
  return val;
});

Map<String, dynamic> _$AverageProgressDtoToJson(AverageProgressDto instance) =>
    <String, dynamic>{
      'averageWin': instance.averageWin,
      'averageLoss': instance.averageLoss,
    };
