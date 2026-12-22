//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'average_progress_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AverageProgressDto {
  /// Returns a new [AverageProgressDto] instance.
  AverageProgressDto({required this.averageWin, required this.averageLoss});

  @JsonKey(name: r'averageWin', required: true, includeIfNull: true)
  final double? averageWin;

  @JsonKey(name: r'averageLoss', required: true, includeIfNull: true)
  final double? averageLoss;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AverageProgressDto &&
          other.averageWin == averageWin &&
          other.averageLoss == averageLoss;

  @override
  int get hashCode =>
      (averageWin == null ? 0 : averageWin.hashCode) +
      (averageLoss == null ? 0 : averageLoss.hashCode);

  factory AverageProgressDto.fromJson(Map<String, dynamic> json) =>
      _$AverageProgressDtoFromJson(json);

  Map<String, dynamic> toJson() => _$AverageProgressDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
