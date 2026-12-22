enum QueueType { tank, damage, support, open }

enum RankSystem { standard, stadium }

enum HeroRole { tank, damage, support }

enum MapType { control, escort, hybrid, push, flashpoint, clash, payloadRace }

class GameMode {
  const GameMode({
    required this.id,
    required this.slug,
    required this.name,
    required this.teamSize,
    required this.rankSystem,
    required this.allowedQueues,
    required this.displayOrder,
    required this.isActive,
  });

  final int id;
  final String slug;
  final String name;
  final int teamSize;
  final RankSystem rankSystem;
  final Set<QueueType> allowedQueues;
  final int displayOrder;
  final bool isActive;

  factory GameMode.fromJson(Map<String, dynamic> json) => GameMode(
        id: json['id'] as int,
        slug: json['slug'] as String,
        name: json['name'] as String,
        teamSize: json['teamSize'] as int,
        rankSystem: _rankSystemFromJson(json['rankSystem']),
        allowedQueues: _queuesFromJson(json['allowedQueues']),
        displayOrder: json['displayOrder'] as int,
        isActive: json['isActive'] as bool,
      );
}

class HeroDto {
  const HeroDto({
    required this.id,
    required this.slug,
    required this.name,
    required this.role,
    required this.subRole,
    required this.imageUrl,
  });

  final int id;
  final String slug;
  final String name;
  final HeroRole role;
  final String? subRole;
  final String? imageUrl;

  factory HeroDto.fromJson(Map<String, dynamic> json) => HeroDto(
        id: json['id'] as int,
        slug: json['slug'] as String,
        name: json['name'] as String,
        role: _heroRoleFromJson(json['role']),
        subRole: json['subRole'] as String?,
        imageUrl: json['imageUrl'] as String?,
      );
}

class MapDto {
  const MapDto({
    required this.id,
    required this.slug,
    required this.name,
    required this.type,
    required this.imageUrl,
  });

  final int id;
  final String slug;
  final String name;
  final MapType type;
  final String? imageUrl;

  factory MapDto.fromJson(Map<String, dynamic> json) => MapDto(
        id: json['id'] as int,
        slug: json['slug'] as String,
        name: json['name'] as String,
        type: _mapTypeFromJson(json['type']),
        imageUrl: json['imageUrl'] as String?,
      );
}

class SeasonSummary {
  const SeasonSummary({
    required this.id,
    required this.seasonGroupId,
    required this.gameModeId,
    required this.gameModeSlug,
    required this.gameModeName,
    required this.seasonGroupName,
    required this.number,
    required this.startDate,
    required this.endDate,
  });

  final int id;
  final int seasonGroupId;
  final int gameModeId;
  final String gameModeSlug;
  final String gameModeName;
  final String seasonGroupName;
  final int number;
  final DateTime startDate;
  final DateTime? endDate;

  factory SeasonSummary.fromJson(Map<String, dynamic> json) => SeasonSummary(
        id: json['id'] as int,
        seasonGroupId: json['seasonGroupId'] as int,
        gameModeId: json['gameModeId'] as int,
        gameModeSlug: json['gameModeSlug'] as String,
        gameModeName: json['gameModeName'] as String,
        seasonGroupName: json['seasonGroupName'] as String,
        number: json['number'] as int,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] == null ? null : DateTime.parse(json['endDate'] as String),
      );
}

class SeasonDto extends SeasonSummary {
  const SeasonDto({
    required super.id,
    required super.seasonGroupId,
    required super.gameModeId,
    required super.gameModeSlug,
    required super.gameModeName,
    required super.seasonGroupName,
    required super.number,
    required super.startDate,
    required super.endDate,
    required this.heroPool,
    required this.mapPool,
  });

  final List<HeroDto> heroPool;
  final List<MapDto> mapPool;

  factory SeasonDto.fromJson(Map<String, dynamic> json) {
    final summary = SeasonSummary.fromJson(json);
    return SeasonDto(
      id: summary.id,
      seasonGroupId: summary.seasonGroupId,
      gameModeId: summary.gameModeId,
      gameModeSlug: summary.gameModeSlug,
      gameModeName: summary.gameModeName,
      seasonGroupName: summary.seasonGroupName,
      number: summary.number,
      startDate: summary.startDate,
      endDate: summary.endDate,
      heroPool: (json['heroPool'] as List<dynamic>).map((item) => HeroDto.fromJson(item as Map<String, dynamic>)).toList(),
      mapPool: (json['mapPool'] as List<dynamic>).map((item) => MapDto.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}

class RankDto {
  const RankDto({required this.tier, required this.division, required this.progress, required this.score});

  final int tier;
  final int division;
  final int progress;
  final int score;

  factory RankDto.fromJson(Map<String, dynamic> json) => RankDto(
        tier: json['tier'] as int,
        division: json['division'] as int,
        progress: json['progress'] as int,
        score: json['score'] as int,
      );
}

class SaveGameRequest {
  const SaveGameRequest({
    required this.seasonId,
    required this.queue,
    required this.mapId,
    required this.heroIds,
    required this.squadMembers,
    required this.allyScore,
    required this.enemyScore,
    required this.isPlacement,
    required this.playedAt,
    required this.tier,
    required this.division,
    required this.progress,
  });

  final int seasonId;
  final QueueType queue;
  final int mapId;
  final List<int> heroIds;
  final List<String> squadMembers;
  final int allyScore;
  final int enemyScore;
  final bool isPlacement;
  final DateTime playedAt;
  final int tier;
  final int division;
  final int progress;

  Map<String, dynamic> toJson() => {
        'seasonId': seasonId,
        'queue': _queueToApiName(queue),
        'mapId': mapId,
        'heroIds': heroIds,
        'squadMembers': squadMembers,
        'allyScore': allyScore,
        'enemyScore': enemyScore,
        'isPlacement': isPlacement,
        'playedAt': playedAt.toUtc().toIso8601String(),
        'rank': {'tier': tier, 'division': division, 'progress': progress},
      };
}

class GameDto {
  const GameDto({
    required this.id,
    required this.seasonId,
    required this.queue,
    required this.map,
    required this.heroes,
    required this.squadMembers,
    required this.allyScore,
    required this.enemyScore,
    required this.isPlacement,
    required this.playedAt,
    required this.rank,
  });

  final int id;
  final int seasonId;
  final QueueType queue;
  final MapDto map;
  final List<HeroDto> heroes;
  final List<String> squadMembers;
  final int allyScore;
  final int enemyScore;
  final bool isPlacement;
  final DateTime playedAt;
  final RankDto rank;

  factory GameDto.fromJson(Map<String, dynamic> json) => GameDto(
        id: json['id'] as int,
        seasonId: json['seasonId'] as int,
        queue: _queueFromJson(json['queue']),
        map: MapDto.fromJson(json['map'] as Map<String, dynamic>),
        heroes: (json['heroes'] as List<dynamic>).map((item) => HeroDto.fromJson(item as Map<String, dynamic>)).toList(),
        squadMembers: (json['squadMembers'] as List<dynamic>).cast<String>(),
        allyScore: json['allyScore'] as int,
        enemyScore: json['enemyScore'] as int,
        isPlacement: json['isPlacement'] as bool,
        playedAt: DateTime.parse(json['playedAt'] as String),
        rank: RankDto.fromJson(json['rank'] as Map<String, dynamic>),
      );
}

class PagedResult<T> {
  const PagedResult({required this.items, required this.totalCount, required this.page, required this.pageSize});

  final List<T> items;
  final int totalCount;
  final int page;
  final int pageSize;

  factory PagedResult.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJson) => PagedResult(
        items: (json['items'] as List<dynamic>).map((item) => fromJson(item as Map<String, dynamic>)).toList(),
        totalCount: json['totalCount'] as int,
        page: json['page'] as int,
        pageSize: json['pageSize'] as int,
      );
}

QueueType _queueFromJson(Object? value) => switch (_normalizedEnum(value)) {
      'tank' => QueueType.tank,
      'damage' => QueueType.damage,
      'support' => QueueType.support,
      'open' => QueueType.open,
      _ => throw FormatException('Unknown queue: $value'),
    };

RankSystem _rankSystemFromJson(Object? value) => switch (_normalizedEnum(value)) {
      'standard' => RankSystem.standard,
      'stadium' => RankSystem.stadium,
      _ => throw FormatException('Unknown rank system: $value'),
    };

HeroRole _heroRoleFromJson(Object? value) => switch (_normalizedEnum(value)) {
      'tank' => HeroRole.tank,
      'damage' => HeroRole.damage,
      'support' => HeroRole.support,
      _ => throw FormatException('Unknown hero role: $value'),
    };

MapType _mapTypeFromJson(Object? value) => switch (_normalizedEnum(value)) {
      'control' => MapType.control,
      'escort' => MapType.escort,
      'hybrid' => MapType.hybrid,
      'push' => MapType.push,
      'flashpoint' => MapType.flashpoint,
      'clash' => MapType.clash,
      'payloadrace' => MapType.payloadRace,
      _ => throw FormatException('Unknown map type: $value'),
    };

Set<QueueType> _queuesFromJson(Object? value) {
  if (value is num) {
    return {
      if (value.toInt() & 1 != 0) QueueType.tank,
      if (value.toInt() & 2 != 0) QueueType.damage,
      if (value.toInt() & 4 != 0) QueueType.support,
      if (value.toInt() & 8 != 0) QueueType.open,
    };
  }

  if (value is String) {
    return value.split(',').map((item) => _queueFromJson(item.trim())).toSet();
  }

  throw FormatException('Unknown queue flags: $value');
}

String _normalizedEnum(Object? value) => value.toString().split('.').last.trim().toLowerCase().replaceAll('_', '');

String _queueToApiName(QueueType queue) => switch (queue) {
      QueueType.tank => 'Tank',
      QueueType.damage => 'Damage',
      QueueType.support => 'Support',
      QueueType.open => 'Open',
    };