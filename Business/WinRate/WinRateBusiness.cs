using Business.Contracts;
using DomainModel;
using DomainModel.Types;
using Dto;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;

namespace Business.WinRate;

public sealed class WinRateBusiness(ICurrentUser currentUser, IGameRepository repository)
    : BaseBusiness(currentUser), IWinRateBusiness
{
    public async Task<SeriesDto> ByHeroAsync(
        int seasonId,
        QueueType? queue,
        Role? role = null,
        CancellationToken cancellationToken = default)
    {
        var games = await GetGamesAsync(seasonId, queue, cancellationToken);
        var groups = games
            .SelectMany(game => game.Heroes)
            .DistinctBy(hero => hero.Id)
            .Where(hero => role is null || hero.Role == role)
            .Select(hero => new OutcomeGroup(
                hero.Name,
                games.Where(game => game.Heroes.Any(gameHero => gameHero.Id == hero.Id)).ToList()))
            .OrderByDescending(group => GetRates(group.Games).Win)
            .ToList();

        return BuildSeries(groups);
    }

    public async Task<SeriesDto> ByQueueAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default)
    {
        var games = await GetGamesAsync(seasonId, queue, cancellationToken);
        var groups = games
            .GroupBy(game => game.Queue)
            .OrderBy(group => group.Key)
            .Select(group => new OutcomeGroup(
                group.Key == QueueType.Open ? "Open Queue" : group.Key.ToString(),
                group.ToList()))
            .ToList();

        return BuildSeries(groups);
    }

    public async Task<SeriesDto> ByWeekdayAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default)
    {
        var games = await GetGamesAsync(seasonId, queue, cancellationToken);
        var groups = games
            .GroupBy(game => game.PlayedAt.DayOfWeek)
            .OrderBy(group => group.Key)
            .Select(group => new OutcomeGroup(group.Key.ToString(), group.ToList()))
            .ToList();

        return BuildSeries(groups);
    }

    public async Task<SeriesDto> ByHourAsync(
        int seasonId,
        QueueType? queue,
        DayOfWeek? dayOfWeek = null,
        CancellationToken cancellationToken = default)
    {
        var games = await GetGamesAsync(seasonId, queue, cancellationToken);
        var groups = Enumerable.Range(0, 24)
            .Select(hour => new OutcomeGroup(
                $"{hour:00}:00",
                games.Where(game => game.PlayedAt.Hour == hour &&
                                    (dayOfWeek is null || game.PlayedAt.DayOfWeek == dayOfWeek))
                    .ToList()))
            .ToList();

        return BuildSeries(groups);
    }

    private async Task<List<Game>> GetGamesAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken)
    {
        return await repository.ForUser(CurrentUserId, seasonId, queue)
            .AsSplitQuery()
            .ToListAsync(cancellationToken);
    }

    private static SeriesDto BuildSeries(IReadOnlyList<OutcomeGroup> groups)
    {
        var rates = groups.Select(group => GetRates(group.Games)).ToList();
        return new SeriesDto(
            groups.Select(group => group.Label).ToList(),
            [
                new SeriesItemDto("Win rate (%)", rates.Select(rate => rate.Win).ToList()),
                new SeriesItemDto("Draw rate (%)", rates.Select(rate => rate.Draw).ToList()),
                new SeriesItemDto("Loss rate (%)", rates.Select(rate => rate.Loss).ToList())
            ]);
    }

    private static OutcomeRates GetRates(IReadOnlyCollection<Game> games)
    {
        if (games.Count == 0)
        {
            return new OutcomeRates(0, 0, 0);
        }

        var wins = games.Count(game => game.AllyScore > game.EnemyScore);
        var draws = games.Count(game => game.AllyScore == game.EnemyScore);
        var losses = games.Count - wins - draws;
        return new OutcomeRates(
            wins * 100d / games.Count,
            draws * 100d / games.Count,
            losses * 100d / games.Count);
    }

    private sealed record OutcomeGroup(string Label, IReadOnlyList<Game> Games);

    private sealed record OutcomeRates(double Win, double Draw, double Loss);
}