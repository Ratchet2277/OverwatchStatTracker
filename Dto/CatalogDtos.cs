using DomainModel.Types;

namespace Dto;

public sealed record GameModeDto(
    int Id,
    string Slug,
    string Name,
    int TeamSize,
    RankSystem RankSystem,
    IReadOnlyList<QueueType> AllowedQueues,
    int DisplayOrder,
    bool IsActive);

public sealed record SeasonSummaryDto(
    int Id,
    int SeasonGroupId,
    int GameModeId,
    string GameModeSlug,
    string GameModeName,
    string SeasonGroupName,
    int Number,
    DateOnly StartDate,
    DateOnly? EndDate);

public sealed record SeasonGroupDto(
    int Id,
    string Name,
    int Number,
    DateOnly StartDate,
    DateOnly? EndDate,
    IReadOnlyList<SeasonSummaryDto> Seasons);

public sealed record SeasonDto(
    int Id,
    int SeasonGroupId,
    int GameModeId,
    string GameModeSlug,
    string GameModeName,
    string SeasonGroupName,
    int Number,
    DateOnly StartDate,
    DateOnly? EndDate,
    IReadOnlyList<HeroDto> HeroPool,
    IReadOnlyList<MapDto> MapPool);

public sealed record HeroDto(
    int Id,
    string Slug,
    string Name,
    Role Role,
    string? SubRole,
    string? ImageUrl);

public sealed record MapDto(
    int Id,
    string Slug,
    string Name,
    MapType Type,
    string? ImageUrl);