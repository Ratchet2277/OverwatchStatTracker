// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exchange_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExchangeRequest _$ExchangeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExchangeRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code']);
      final val = ExchangeRequest(
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ExchangeRequestToJson(ExchangeRequest instance) =>
    <String, dynamic>{'code': instance.code};
