//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:overwatch_tracker/api/generated/model/game_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'paged_result_of_game_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PagedResultOfGameDto {
  /// Returns a new [PagedResultOfGameDto] instance.
  PagedResultOfGameDto({
    required this.items,

    required this.totalCount,

    required this.page,

    required this.pageSize,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<GameDto> items;

  @JsonKey(name: r'totalCount', required: true, includeIfNull: false)
  final int totalCount;

  @JsonKey(name: r'page', required: true, includeIfNull: false)
  final int page;

  @JsonKey(name: r'pageSize', required: true, includeIfNull: false)
  final int pageSize;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PagedResultOfGameDto &&
          other.items == items &&
          other.totalCount == totalCount &&
          other.page == page &&
          other.pageSize == pageSize;

  @override
  int get hashCode =>
      items.hashCode + totalCount.hashCode + page.hashCode + pageSize.hashCode;

  factory PagedResultOfGameDto.fromJson(Map<String, dynamic> json) =>
      _$PagedResultOfGameDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PagedResultOfGameDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
