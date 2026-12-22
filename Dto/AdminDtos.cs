using System.ComponentModel.DataAnnotations;
using DomainModel.Types;

namespace Dto;

public sealed record SaveHeroRequest(
    [param: Required, StringLength(100)] string Slug,
    [param: Required, StringLength(100)] string Name,
    Role Role,
    [param: StringLength(100)] string? SubRole,
    [param: StringLength(500)] string? ImageUrl,
    IReadOnlyList<int>? AttachToSeasonIds);

public sealed record SaveMapRequest(
    [param: Required, StringLength(100)] string Slug,
    [param: Required, StringLength(100)] string Name,
    MapType Type,
    [param: StringLength(500)] string? ImageUrl,
    IReadOnlyList<int>? AttachToSeasonIds);

public sealed record SaveGameModeRequest(
    [param: Required, StringLength(100)] string Slug,
    [param: Required, StringLength(100)] string Name,
    [param: Range(1, 12)] int TeamSize,
    RankSystem RankSystem,
    IReadOnlyList<QueueType> AllowedQueues,
    int DisplayOrder,
    bool IsActive);

public sealed record SeasonModeDraftDto(
    int ModeId,
    string ModeSlug,
    string ModeName,
    bool Include,
    IReadOnlyList<int> HeroIds,
    IReadOnlyList<int> MapIds);

public sealed record SeasonGroupDraftDto(IReadOnlyList<SeasonModeDraftDto> Seasons);

public sealed record CreateSeasonRequest(
    int ModeId,
    bool Include,
    IReadOnlyList<int> HeroIds,
    IReadOnlyList<int> MapIds);

public sealed record CreateSeasonGroupRequest(
    [param: Required, StringLength(100)] string Name,
    [param: Range(1, int.MaxValue)] int Number,
    DateOnly StartDate,
    DateOnly? EndDate,
    IReadOnlyList<CreateSeasonRequest> Seasons);

public sealed record UpdateSeasonGroupRequest(
    [param: Required, StringLength(100)] string Name,
    [param: Range(1, int.MaxValue)] int Number,
    DateOnly StartDate,
    DateOnly? EndDate);

public sealed record UpdateSeasonPoolsRequest(
    IReadOnlyList<int> HeroIds,
    IReadOnlyList<int> MapIds);