//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'season_mode_draft_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SeasonModeDraftDto {
  /// Returns a new [SeasonModeDraftDto] instance.
  SeasonModeDraftDto({
    required this.modeId,

    required this.modeSlug,

    required this.modeName,

    required this.include,

    required this.heroIds,

    required this.mapIds,
  });

  @JsonKey(name: r'modeId', required: true, includeIfNull: false)
  final int modeId;

  @JsonKey(name: r'modeSlug', required: true, includeIfNull: false)
  final String modeSlug;

  @JsonKey(name: r'modeName', required: true, includeIfNull: false)
  final String modeName;

  @JsonKey(name: r'include', required: true, includeIfNull: false)
  final bool include;

  @JsonKey(name: r'heroIds', required: true, includeIfNull: false)
  final List<int> heroIds;

  @JsonKey(name: r'mapIds', required: true, includeIfNull: false)
  final List<int> mapIds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeasonModeDraftDto &&
          other.modeId == modeId &&
          other.modeSlug == modeSlug &&
          other.modeName == modeName &&
          other.include == include &&
          other.heroIds == heroIds &&
          other.mapIds == mapIds;

  @override
  int get hashCode =>
      modeId.hashCode +
      modeSlug.hashCode +
      modeName.hashCode +
      include.hashCode +
      heroIds.hashCode +
      mapIds.hashCode;

  factory SeasonModeDraftDto.fromJson(Map<String, dynamic> json) =>
      _$SeasonModeDraftDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SeasonModeDraftDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
