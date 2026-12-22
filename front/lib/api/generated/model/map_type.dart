//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum MapType {
  @JsonValue(r'Control')
  control(r'Control'),
  @JsonValue(r'Escort')
  escort(r'Escort'),
  @JsonValue(r'Hybrid')
  hybrid(r'Hybrid'),
  @JsonValue(r'Push')
  push(r'Push'),
  @JsonValue(r'Flashpoint')
  flashpoint(r'Flashpoint'),
  @JsonValue(r'Clash')
  clash(r'Clash'),
  @JsonValue(r'PayloadRace')
  payloadRace(r'PayloadRace'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MapType(this.value);

  final String value;

  @override
  String toString() => value;
}
