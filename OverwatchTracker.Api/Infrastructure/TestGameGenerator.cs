using System.ComponentModel.DataAnnotations;
using DAL;
using DomainModel;
using DomainModel.Types;
using Microsoft.EntityFrameworkCore;

namespace OverwatchTracker.Api.Infrastructure;

public sealed class TestGameGenerator(TrackerContext context)
{
    public const int MaximumGameCount = 500;

    public async Task<int> GenerateForUserAsync(
        string userId,
        int seasonId,
        int count,
        int? seed = null,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(userId))
        {
            throw new ValidationException("A target user is required.");
        }

        if (seasonId < 1)
        {
            throw new ValidationException("Season ID must be positive.");
        }

        if (count is < 1 or > MaximumGameCount)
        {
            throw new ValidationException($"Count must be between 1 and {MaximumGameCount}.");
        }

        if (!await context.Users.AnyAsync(user => user.Id == userId, cancellationToken))
        {
            throw new ValidationException("The target user does not exist.");
        }

        var season = await context.Seasons
            .Include(value => value.GameMode)
            .Include(value => value.SeasonGroup)
            .Include(value => value.HeroPool)
            .Include(value => value.MapPool)
            .SingleOrDefaultAsync(value => value.Id == seasonId, cancellationToken);
        if (season is null)
        {
            throw new ValidationException("The selected season does not exist.");
        }

        if (season.HeroPool.Count == 0 || season.MapPool.Count == 0)
        {
            throw new ValidationException("The selected season must have at least one hero and one map in its pools.");
        }

        var queues = Enum.GetValues<QueueType>()
            .Where(queue => (season.GameMode.AllowedQueues & ToQueueFlag(queue)) != 0)
            .ToArray();
        if (queues.Length == 0)
        {
            throw new ValidationException("The selected game mode does not allow any queues.");
        }

        var random = seed.HasValue ? new Random(seed.Value) : Random.Shared;
        var now = DateTimeOffset.UtcNow;
        var seasonStart = new DateTimeOffset(
            season.SeasonGroup.StartDate.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc));
        var seasonEndDate = season.SeasonGroup.EndDate is { } endDate && endDate < DateOnly.FromDateTime(now.UtcDateTime)
            ? endDate.AddDays(1)
            : DateOnly.FromDateTime(now.UtcDateTime).AddDays(1);
        var latestSeasonTime = new DateTimeOffset(seasonEndDate.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc));
        var latestPlayedAt = latestSeasonTime < now ? latestSeasonTime : now;
        var availableMinutes = (long)(latestPlayedAt - seasonStart).TotalMinutes;
        if (availableMinutes <= 0)
        {
            throw new ValidationException("The selected season has no dates available for generated games.");
        }

        var maximumTier = season.GameMode.RankSystem == RankSystem.Stadium ? 6 : 7;
        var games = new List<Game>(count);
        for (var index = 0; index < count; index++)
        {
            var allyScore = random.Next(0, 5);
            var enemyScore = random.Next(0, 5);
            if (allyScore == enemyScore)
            {
                enemyScore = (enemyScore + 1) % 5;
            }

            var playedAt = seasonStart.AddMinutes(random.NextInt64(availableMinutes));
            var heroCount = random.Next(1, Math.Min(3, season.HeroPool.Count) + 1);
            var heroes = season.HeroPool
                .OrderBy(_ => random.Next())
                .Take(heroCount)
                .ToList();

            games.Add(new Game
            {
                UserId = userId,
                SeasonId = season.Id,
                Season = season,
                Queue = queues[random.Next(queues.Length)],
                Map = season.MapPool[random.Next(season.MapPool.Count)],
                Heroes = heroes,
                AllyScore = allyScore,
                EnemyScore = enemyScore,
                IsPlacement = random.Next(10) == 0,
                PlayedAt = playedAt,
                Rank = new Rank(
                    random.Next(maximumTier + 1),
                    random.Next(1, 6),
                    random.Next(0, 101))
            });
        }

        context.Games.AddRange(games);
        await context.SaveChangesAsync(cancellationToken);
        return games.Count;
    }

    private static QueueFlags ToQueueFlag(QueueType queue) => queue switch
    {
        QueueType.Tank => QueueFlags.Tank,
        QueueType.Damage => QueueFlags.Damage,
        QueueType.Support => QueueFlags.Support,
        QueueType.Open => QueueFlags.Open,
        _ => QueueFlags.None
    };
}