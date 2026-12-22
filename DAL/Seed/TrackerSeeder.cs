using System.Text.Json;
using System.Text.Json.Serialization;
using DomainModel;
using DomainModel.Types;
using Microsoft.EntityFrameworkCore;

namespace DAL.Seed;

public sealed class TrackerSeeder(TrackerContext context) : ITrackerSeeder
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        Converters = { new JsonStringEnumConverter(JsonNamingPolicy.CamelCase) }
    };

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var heroSeeds = await ReadSeedDataAsync<List<HeroSeed>>("heroes.json", cancellationToken);
        var mapSeeds = await ReadSeedDataAsync<List<MapSeed>>("maps.json", cancellationToken);
        var gameModeSeeds = await ReadSeedDataAsync<List<GameModeSeed>>("game-modes.json", cancellationToken);

        var knownHeroSlugs = (await context.Heroes.Select(hero => hero.Slug).ToListAsync(cancellationToken))
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        foreach (var seed in heroSeeds)
        {
            if (knownHeroSlugs.Add(seed.Slug))
            {
                context.Heroes.Add(new Hero
                {
                    Slug = seed.Slug,
                    Name = seed.Name,
                    Role = seed.Role,
                    SubRole = seed.SubRole,
                    ImageUrl = seed.ImageUrl
                });
            }
        }

        var knownMapSlugs = (await context.Maps.Select(map => map.Slug).ToListAsync(cancellationToken))
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        foreach (var seed in mapSeeds)
        {
            if (knownMapSlugs.Add(seed.Slug))
            {
                context.Maps.Add(new Map
                {
                    Slug = seed.Slug,
                    Name = seed.Name,
                    Type = seed.Type,
                    ImageUrl = seed.ImageUrl
                });
            }
        }

        var knownGameModeSlugs = (await context.GameModes.Select(mode => mode.Slug).ToListAsync(cancellationToken))
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        foreach (var seed in gameModeSeeds)
        {
            if (knownGameModeSlugs.Add(seed.Slug))
            {
                context.GameModes.Add(new GameMode
                {
                    Slug = seed.Slug,
                    Name = seed.Name,
                    TeamSize = seed.TeamSize,
                    RankSystem = seed.RankSystem,
                    AllowedQueues = seed.AllowedQueues,
                    DisplayOrder = seed.DisplayOrder,
                    IsActive = seed.IsActive
                });
            }
        }

        await context.SaveChangesAsync(cancellationToken);

        if (await context.Seasons.AnyAsync(cancellationToken))
        {
            return;
        }

        var seasonGroupSeeds = await ReadSeedDataAsync<List<SeasonGroupSeed>>(
            "season-groups.json",
            cancellationToken);
        var heroesBySlug = (await context.Heroes.ToListAsync(cancellationToken))
            .ToDictionary(hero => hero.Slug, StringComparer.OrdinalIgnoreCase);
        var mapsBySlug = (await context.Maps.ToListAsync(cancellationToken))
            .ToDictionary(map => map.Slug, StringComparer.OrdinalIgnoreCase);
        var gameModesBySlug = (await context.GameModes.ToListAsync(cancellationToken))
            .ToDictionary(mode => mode.Slug, StringComparer.OrdinalIgnoreCase);

        foreach (var groupSeed in seasonGroupSeeds)
        {
            var group = new SeasonGroup
            {
                Name = groupSeed.Name,
                Number = groupSeed.Number,
                StartDate = groupSeed.StartDate,
                EndDate = groupSeed.EndDate
            };

            foreach (var seasonSeed in groupSeed.Seasons)
            {
                if (!gameModesBySlug.TryGetValue(seasonSeed.GameModeSlug, out var gameMode))
                {
                    throw new InvalidOperationException(
                        $"Game mode '{seasonSeed.GameModeSlug}' is missing from the seeded catalog.");
                }

                var heroPool = seasonSeed.HeroPool switch
                {
                    HeroPoolKind.All => heroesBySlug.Values.ToList(),
                    HeroPoolKind.StadiumEligible => heroSeeds
                        .Where(seed => seed.StadiumEligible)
                        .Select(seed => heroesBySlug[seed.Slug])
                        .ToList(),
                    _ => throw new ArgumentOutOfRangeException(nameof(seasonSeed.HeroPool))
                };

                var mapPool = seasonSeed.MapPool switch
                {
                    MapPoolKind.Competitive => mapSeeds
                        .Where(seed => !seed.StadiumOnly)
                        .Select(seed => mapsBySlug[seed.Slug])
                        .ToList(),
                    MapPoolKind.Stadium => mapSeeds
                        .Where(seed => seed.StadiumOnly)
                        .Select(seed => mapsBySlug[seed.Slug])
                        .ToList(),
                    _ => throw new ArgumentOutOfRangeException(nameof(seasonSeed.MapPool))
                };

                group.Seasons.Add(new Season
                {
                    GameMode = gameMode,
                    HeroPool = heroPool,
                    MapPool = mapPool
                });
            }

            context.SeasonGroups.Add(group);
        }

        await context.SaveChangesAsync(cancellationToken);
    }

    private static async Task<T> ReadSeedDataAsync<T>(string fileName, CancellationToken cancellationToken)
        where T : class
    {
        var resourceName = $"DAL.Seed.Data.{fileName}";
        await using var stream = typeof(TrackerSeeder).Assembly.GetManifestResourceStream(resourceName)
            ?? throw new InvalidOperationException($"Embedded seed resource '{resourceName}' was not found.");

        return await JsonSerializer.DeserializeAsync<T>(stream, JsonOptions, cancellationToken)
            ?? throw new InvalidOperationException($"Embedded seed resource '{resourceName}' is empty.");
    }

    private sealed record HeroSeed(
        string Slug,
        string Name,
        Role Role,
        bool StadiumEligible = false,
        string? SubRole = null,
        string? ImageUrl = null);

    private sealed record MapSeed(
        string Slug,
        string Name,
        MapType Type,
        bool StadiumOnly = false,
        string? ImageUrl = null);

    private sealed record GameModeSeed(
        string Slug,
        string Name,
        int TeamSize,
        RankSystem RankSystem,
        QueueFlags AllowedQueues,
        int DisplayOrder,
        bool IsActive);

    private sealed record SeasonGroupSeed(
        string Name,
        int Number,
        DateOnly StartDate,
        DateOnly? EndDate,
        List<SeasonSeed> Seasons);

    private sealed record SeasonSeed(
        string GameModeSlug,
        HeroPoolKind HeroPool,
        MapPoolKind MapPool);

    private enum HeroPoolKind
    {
        All,
        StadiumEligible
    }

    private enum MapPoolKind
    {
        Competitive,
        Stadium
    }
}