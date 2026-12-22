import '../../../core/api/api_client.dart';
import '../../games/domain/game_models.dart';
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

  factory AdminSeasonDraft.fromJson(Map<String, dynamic> json) => AdminSeasonDraft(
        modeId: json['modeId'] as int,
        modeSlug: json['modeSlug'] as String,
        modeName: json['modeName'] as String,
        include: json['include'] as bool,
        heroIds: (json['heroIds'] as List<dynamic>).cast<int>(),
        mapIds: (json['mapIds'] as List<dynamic>).cast<int>(),
      );

  Map<String, dynamic> toJson() => {
        'modeId': modeId,
        'include': include,
        'heroIds': heroIds,
        'mapIds': mapIds,
      };
}

class AdminSeasonGroup {
  const AdminSeasonGroup({
    required this.id,
    required this.name,
    required this.number,
    required this.startDate,
    required this.endDate,
    required this.seasons,
  });

  final int id;
  final String name;
  final int number;
  final DateTime startDate;
  final DateTime? endDate;
  final List<SeasonSummary> seasons;

  factory AdminSeasonGroup.fromJson(Map<String, dynamic> json) => AdminSeasonGroup(
        id: json['id'] as int,
        name: json['name'] as String,
        number: json['number'] as int,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] == null ? null : DateTime.parse(json['endDate'] as String),
        seasons: (json['seasons'] as List<dynamic>)
            .map((item) => SeasonSummary.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class AdminRepository {
  AdminRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<HeroDto>> getHeroes() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/heroes');
    return response.data!.map((item) => HeroDto.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<HeroDto> saveHero({
    int? id,
    required String slug,
    required String name,
    required HeroRole role,
    String? subRole,
    String? imageUrl,
    List<int> attachToSeasonIds = const [],
  }) async {
    final payload = {
      'slug': slug,
      'name': name,
      'role': _roleName(role),
      'subRole': subRole,
      'imageUrl': imageUrl,
      'attachToSeasonIds': attachToSeasonIds,
    };
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>('admin/heroes', data: payload)
        : await _apiClient.dio.put<Map<String, dynamic>>('admin/heroes/$id', data: payload);
    return HeroDto.fromJson(response.data!);
  }

  Future<void> deleteHero(int id) async {
    await _apiClient.dio.delete<void>('admin/heroes/$id');
  }

  Future<List<MapDto>> getMaps() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/maps');
    return response.data!.map((item) => MapDto.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<MapDto> saveMap({
    int? id,
    required String slug,
    required String name,
    required MapType type,
    String? imageUrl,
    List<int> attachToSeasonIds = const [],
  }) async {
    final payload = {
      'slug': slug,
      'name': name,
      'type': _mapTypeName(type),
      'imageUrl': imageUrl,
      'attachToSeasonIds': attachToSeasonIds,
    };
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>('admin/maps', data: payload)
        : await _apiClient.dio.put<Map<String, dynamic>>('admin/maps/$id', data: payload);
    return MapDto.fromJson(response.data!);
  }

  Future<void> deleteMap(int id) async {
    await _apiClient.dio.delete<void>('admin/maps/$id');
  }

  Future<List<GameMode>> getModes() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/modes');
    return response.data!.map((item) => GameMode.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<GameMode> saveMode({int? id, required GameMode mode}) async {
    final payload = {
      'slug': mode.slug,
      'name': mode.name,
      'teamSize': mode.teamSize,
      'rankSystem': mode.rankSystem == RankSystem.standard ? 'Standard' : 'Stadium',
      'allowedQueues': mode.allowedQueues.map(_queueName).join(', '),
      'displayOrder': mode.displayOrder,
      'isActive': mode.isActive,
    };
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>('admin/modes', data: payload)
        : await _apiClient.dio.put<Map<String, dynamic>>('admin/modes/$id', data: payload);
    return GameMode.fromJson(response.data!);
  }

  Future<void> deleteMode(int id) async {
    await _apiClient.dio.delete<void>('admin/modes/$id');
  }

  Future<List<AdminSeasonGroup>> getSeasonGroups() async {
    final response = await _apiClient.dio.get<List<dynamic>>('admin/season-groups');
    return response.data!.map((item) => AdminSeasonGroup.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<List<AdminSeasonDraft>> getSeasonGroupDraft() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>('admin/season-groups/draft');
    return (response.data!['seasons'] as List<dynamic>)
        .map((item) => AdminSeasonDraft.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<AdminSeasonGroup> createSeasonGroup({
    required String name,
    required int number,
    required DateTime startDate,
    DateTime? endDate,
    required List<AdminSeasonDraft> seasons,
  }) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      'admin/season-groups',
      data: {
        'name': name,
        'number': number,
        'startDate': _dateOnly(startDate),
        'endDate': endDate == null ? null : _dateOnly(endDate),
        'seasons': seasons.map((season) => season.toJson()).toList(),
      },
    );
    return AdminSeasonGroup.fromJson(response.data!);
  }

  Future<SeasonDto?> getSeason(int seasonId) => CatalogRepository(_apiClient).getSeason(seasonId);

  Future<List<int>> getCurrentSeasonIds() async {
    final seasons = await getCurrentSeasons();
    return seasons.map((season) => season.id).toList();
  }

  Future<List<SeasonDto>> getCurrentSeasons() async {
    final catalog = CatalogRepository(_apiClient);
    final modes = await catalog.getModes();
    final seasons = await Future.wait(modes.map((mode) => catalog.getCurrentSeason(mode.id)));
    return seasons.whereType<SeasonDto>().toList();
  }

  Future<void> updateSeasonPools(int seasonId, List<int> heroIds, List<int> mapIds) async {
    await _apiClient.dio.put<void>(
      'admin/seasons/$seasonId/pools',
      data: {'heroIds': heroIds, 'mapIds': mapIds},
    );
  }

  String _dateOnly(DateTime value) => value.toIso8601String().split('T').first;

  String _roleName(HeroRole role) => switch (role) {
        HeroRole.tank => 'Tank',
        HeroRole.damage => 'Damage',
        HeroRole.support => 'Support',
      };

  String _queueName(QueueType queue) => switch (queue) {
        QueueType.tank => 'Tank',
        QueueType.damage => 'Damage',
        QueueType.support => 'Support',
        QueueType.open => 'Open',
      };

  String _mapTypeName(MapType type) => switch (type) {
        MapType.control => 'Control',
        MapType.escort => 'Escort',
        MapType.hybrid => 'Hybrid',
        MapType.push => 'Push',
        MapType.flashpoint => 'Flashpoint',
        MapType.clash => 'Clash',
        MapType.payloadRace => 'PayloadRace',
      };
}