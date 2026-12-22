//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'exchange_request.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExchangeRequest {
  /// Returns a new [ExchangeRequest] instance.
  ExchangeRequest({required this.code});

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ExchangeRequest && other.code == code;

  @override
  int get hashCode => code.hashCode;

  factory ExchangeRequest.fromJson(Map<String, dynamic> json) =>
      _$ExchangeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ExchangeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
