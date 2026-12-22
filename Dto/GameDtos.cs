using System.ComponentModel.DataAnnotations;
using DomainModel.Types;

namespace Dto;

public sealed record RankDto(int Tier, int Division, int Progress, int Score);

public sealed record RankInput(
    [param: Range(0, 7)] int Tier,
    [param: Range(1, 5)] int Division,
    [param: Range(0, 100)] int Progress);

public sealed record SaveGameRequest(
    [param: Range(1, int.MaxValue)] int SeasonId,
    QueueType Queue,
    [param: Range(1, int.MaxValue)] int MapId,
    IReadOnlyList<int> HeroIds,
    IReadOnlyList<string> SquadMembers,
    [param: Range(0, int.MaxValue)] int AllyScore,
    [param: Range(0, int.MaxValue)] int EnemyScore,
    bool IsPlacement,
    DateTimeOffset PlayedAt,
    RankInput Rank);

public sealed record GameDto(
    int Id,
    int SeasonId,
    QueueType Queue,
    MapDto Map,
    IReadOnlyList<HeroDto> Heroes,
    IReadOnlyList<string> SquadMembers,
    int AllyScore,
    int EnemyScore,
    bool IsPlacement,
    DateTimeOffset PlayedAt,
    RankDto Rank);

public sealed record PagedResult<T>(
    IReadOnlyList<T> Items,
    int TotalCount,
    int Page,
    int PageSize);