//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum QueueType {
  @JsonValue(r'Tank')
  tank(r'Tank'),
  @JsonValue(r'Damage')
  damage(r'Damage'),
  @JsonValue(r'Support')
  support(r'Support'),
  @JsonValue(r'Open')
  open(r'Open'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const QueueType(this.value);

  final String value;

  @override
  String toString() => value;
}
