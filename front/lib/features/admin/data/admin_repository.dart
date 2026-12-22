import 'package:dio/dio.dart';

import '../../../api/generated/api_models.dart';
import '../../../core/api/api_client.dart';
import '../../modes/data/catalog_repository.dart';

class AdminSeasonDraft {
  const AdminSeasonDraft({
    required this.modeId,
    required this.modeSlug,
    required this.modeName,
    required this.include,
    required this.heroIds,
    required this.mapIds,
  });

  final int modeId;
  final String modeSlug;
  final String modeName;
  final bool include;
  final List<int> heroIds;
  final List<int> mapIds;

  factory AdminSeasonDraft.fromDto(SeasonModeDraftDto draft) =>
      AdminSeasonDraft(
        modeId: draft.modeId,
        modeSlug: draft.modeSlug,
        modeName: draft.modeName,
        include: draft.include,
        heroIds: draft.heroIds,
        mapIds: draft.mapIds,
      );

  CreateSeasonRequest toRequest() => CreateSeasonRequest(
    modeId: modeId,
    include: include,
    heroIds: heroIds,
    mapIds: mapIds,
  );
}

class AdminRepository {
  AdminRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<bool> canGenerateTestGames() async {
    try {
      await _apiClient.dio.get<void>('admin/development/test-games');
      return true;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return false;
      }
      rethrow;
    }
  }

  Future<void> generateTestGames({
    required int seasonId,
    required int count,
  }) async {
    await _apiClient.dio.post<void>(
      'admin/development/test-games',
      queryParameters: {'seasonId': seasonId, 'count': count},
    );
  }

  Future<List<HeroDto>> getHeroes() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/heroes');
    return response.data!
        .map((item) => HeroDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<HeroDto> saveHero({
    int? id,
    required String slug,
    required String name,
    required Role role,
    String? subRole,
    String? imageUrl,
    List<int> attachToSeasonIds = const [],
  }) async {
    final payload = SaveHeroRequest(
      slug: slug,
      name: name,
      role: role,
      subRole: subRole,
      imageUrl: imageUrl,
      attachToSeasonIds: attachToSeasonIds,
    ).toJson();
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>(
            'admin/heroes',
            data: payload,
          )
        : await _apiClient.dio.put<Map<String, dynamic>>(
            'admin/heroes/$id',
            data: payload,
          );
    return HeroDto.fromJson(response.data!);
  }

  Future<void> deleteHero(int id) async {
    await _apiClient.dio.delete<void>('admin/heroes/$id');
  }

  Future<List<MapDto>> getMaps() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/maps');
    return response.data!
        .map((item) => MapDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<MapDto> saveMap({
    int? id,
    required String slug,
    required String name,
    required MapType type,
    String? imageUrl,
    List<int> attachToSeasonIds = const [],
  }) async {
    final payload = SaveMapRequest(
      slug: slug,
      name: name,
      type: type,
      imageUrl: imageUrl,
      attachToSeasonIds: attachToSeasonIds,
    ).toJson();
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>(
            'admin/maps',
            data: payload,
          )
        : await _apiClient.dio.put<Map<String, dynamic>>(
            'admin/maps/$id',
            data: payload,
          );
    return MapDto.fromJson(response.data!);
  }

  Future<void> deleteMap(int id) async {
    await _apiClient.dio.delete<void>('admin/maps/$id');
  }

  Future<List<GameModeDto>> getModes() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/modes');
    return response.data!
        .map((item) => GameModeDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<GameModeDto> saveMode({int? id, required GameModeDto mode}) async {
    final payload = SaveGameModeRequest(
      slug: mode.slug,
      name: mode.name,
      teamSize: mode.teamSize,
      rankSystem: mode.rankSystem,
      allowedQueues: mode.allowedQueues,
      displayOrder: mode.displayOrder,
      isActive: mode.isActive,
    ).toJson();
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>(
            'admin/modes',
            data: payload,
          )
        : await _apiClient.dio.put<Map<String, dynamic>>(
            'admin/modes/$id',
            data: payload,
          );
    return GameModeDto.fromJson(response.data!);
  }

  Future<void> deleteMode(int id) async {
    await _apiClient.dio.delete<void>('admin/modes/$id');
  }

  Future<List<SeasonGroupDto>> getSeasonGroups() async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      'admin/season-groups',
    );
    return response.data!
        .map((item) => SeasonGroupDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<AdminSeasonDraft>> getSeasonGroupDraft() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      'admin/season-groups/draft',
    );
    final draft = SeasonGroupDraftDto.fromJson(response.data!);
    return draft.seasons.map(AdminSeasonDraft.fromDto).toList();
  }

  Future<SeasonGroupDto> createSeasonGroup({
    required String name,
    required int number,
    required DateTime startDate,
    DateTime? endDate,
    required List<AdminSeasonDraft> seasons,
  }) async {
    final payload =
        CreateSeasonGroupRequest(
            name: name,
            number: number,
            startDate: startDate,
            endDate: endDate,
            seasons: seasons.map((season) => season.toRequest()).toList(),
          ).toJson()
          ..['startDate'] = _dateOnly(startDate)
          ..['endDate'] = endDate == null ? null : _dateOnly(endDate);
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      'admin/season-groups',
      data: payload,
    );
    return SeasonGroupDto.fromJson(response.data!);
  }

  Future<SeasonDto?> getSeason(int seasonId) =>
      CatalogRepository(_apiClient).getSeason(seasonId);

  Future<List<int>> getCurrentSeasonIds() async {
    final seasons = await getCurrentSeasons();
    return seasons.map((season) => season.id).toList();
  }

  Future<List<SeasonDto>> getCurrentSeasons() async {
    final catalog = CatalogRepository(_apiClient);
    final modes = await catalog.getModes();
    final seasons = await Future.wait(
      modes.map((mode) => catalog.getCurrentSeason(mode.id)),
    );
    return seasons.whereType<SeasonDto>().toList();
  }

  Future<void> updateSeasonPools(
    int seasonId,
    List<int> heroIds,
    List<int> mapIds,
  ) async {
    await _apiClient.dio.put<void>(
      'admin/seasons/$seasonId/pools',
      data: UpdateSeasonPoolsRequest(heroIds: heroIds, mapIds: mapIds).toJson(),
    );
  }

  String _dateOnly(DateTime value) => value.toIso8601String().split('T').first;
}
