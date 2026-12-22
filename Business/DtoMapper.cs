using DomainModel;
using DomainModel.Types;
using Dto;

namespace Business;

internal static class DtoMapper
{
    public static GameModeDto ToDto(GameMode mode) => new(
        mode.Id,
        mode.Slug,
        mode.Name,
        mode.TeamSize,
        mode.RankSystem,
        mode.AllowedQueues.ToQueueTypes(),
        mode.DisplayOrder,
        mode.IsActive);

    public static HeroDto ToDto(Hero hero) => new(
        hero.Id,
        hero.Slug,
        hero.Name,
        hero.Role,
        hero.SubRole,
        hero.ImageUrl);

    public static MapDto ToDto(Map map) => new(
        map.Id,
        map.Slug,
        map.Name,
        map.Type,
        map.ImageUrl);

    public static SeasonSummaryDto ToSummaryDto(Season season) => new(
        season.Id,
        season.SeasonGroupId,
        season.GameModeId,
        season.GameMode.Slug,
        season.GameMode.Name,
        season.SeasonGroup.Name,
        season.SeasonGroup.Number,
        season.SeasonGroup.StartDate,
        season.SeasonGroup.EndDate);

    public static SeasonDto ToDto(Season season) => new(
        season.Id,
        season.SeasonGroupId,
        season.GameModeId,
        season.GameMode.Slug,
        season.GameMode.Name,
        season.SeasonGroup.Name,
        season.SeasonGroup.Number,
        season.SeasonGroup.StartDate,
        season.SeasonGroup.EndDate,
        season.HeroPool.OrderBy(hero => hero.Name).Select(ToDto).ToList(),
        season.MapPool.OrderBy(map => map.Name).Select(ToDto).ToList());

    public static SeasonGroupDto ToDto(SeasonGroup group) => new(
        group.Id,
        group.Name,
        group.Number,
        group.StartDate,
        group.EndDate,
        group.Seasons
            .OrderBy(season => season.GameMode.DisplayOrder)
            .Select(ToSummaryDto)
            .ToList());

    public static GameDto ToDto(Game game) => new(
        game.Id,
        game.SeasonId,
        game.Queue,
        ToDto(game.Map),
        game.Heroes.OrderBy(hero => hero.Name).Select(ToDto).ToList(),
        game.SquadMembers.OrderBy(member => member.Name).Select(member => member.Name).ToList(),
        game.AllyScore,
        game.EnemyScore,
        game.IsPlacement,
        game.PlayedAt,
        new RankDto(game.Rank.Tier, game.Rank.Division, game.Rank.Progress, game.Rank.Score));
}