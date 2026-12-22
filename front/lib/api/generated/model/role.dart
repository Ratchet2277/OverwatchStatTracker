//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum Role {
  @JsonValue(r'Damage')
  damage(r'Damage'),
  @JsonValue(r'Support')
  support(r'Support'),
  @JsonValue(r'Tank')
  tank(r'Tank'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const Role(this.value);

  final String value;

  @override
  String toString() => value;
}
