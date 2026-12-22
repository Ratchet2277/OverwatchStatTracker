using System.ComponentModel.DataAnnotations;
using System.Text.RegularExpressions;
using Business.Contracts;
using DAL;
using DomainModel;
using DomainModel.Types;
using Dto;
using Microsoft.EntityFrameworkCore;

namespace Business;

public sealed class AdminCatalogBusiness(TrackerContext context) : IAdminCatalogBusiness
{
    public async Task<IReadOnlyList<HeroDto>> GetHeroesAsync(CancellationToken cancellationToken = default)
    {
        return (await context.Heroes.AsNoTracking().OrderBy(hero => hero.Name).ToListAsync(cancellationToken))
            .Select(DtoMapper.ToDto)
            .ToList();
    }

    public async Task<HeroDto> CreateHeroAsync(SaveHeroRequest request, CancellationToken cancellationToken = default)
    {
        var slug = NormalizeSlug(request.Slug);
        await EnsureSlugIsUniqueAsync<Hero>(slug, cancellationToken);
        var hero = new Hero
        {
            Slug = slug,
            Name = request.Name.Trim(),
            Role = request.Role,
            SubRole = request.SubRole?.Trim(),
            ImageUrl = request.ImageUrl?.Trim()
        };

        foreach (var season in await GetSeasonsAsync(request.AttachToSeasonIds, cancellationToken))
        {
            season.HeroPool.Add(hero);
        }

        context.Heroes.Add(hero);
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(hero);
    }

    public async Task<HeroDto?> UpdateHeroAsync(
        int id,
        SaveHeroRequest request,
        CancellationToken cancellationToken = default)
    {
        var hero = await context.Heroes.SingleOrDefaultAsync(hero => hero.Id == id, cancellationToken);
        if (hero is null)
        {
            return null;
        }

        var slug = NormalizeSlug(request.Slug);
        await EnsureSlugIsUniqueAsync<Hero>(slug, cancellationToken, id);
        hero.Slug = slug;
        hero.Name = request.Name.Trim();
        hero.Role = request.Role;
        hero.SubRole = request.SubRole?.Trim();
        hero.ImageUrl = request.ImageUrl?.Trim();
        await AttachHeroToSeasonsAsync(hero, request.AttachToSeasonIds, cancellationToken);
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(hero);
    }

    public async Task<bool> DeleteHeroAsync(int id, CancellationToken cancellationToken = default)
    {
        var hero = await context.Heroes.SingleOrDefaultAsync(hero => hero.Id == id, cancellationToken);
        if (hero is null)
        {
            return false;
        }

        if (await context.Games.AnyAsync(game => game.Heroes.Any(gameHero => gameHero.Id == id), cancellationToken))
        {
            throw new ValidationException("A hero used in recorded games cannot be deleted.");
        }

        context.Heroes.Remove(hero);
        await context.SaveChangesAsync(cancellationToken);
        return true;
    }

    public async Task<IReadOnlyList<MapDto>> GetMapsAsync(CancellationToken cancellationToken = default)
    {
        return (await context.Maps.AsNoTracking().OrderBy(map => map.Name).ToListAsync(cancellationToken))
            .Select(DtoMapper.ToDto)
            .ToList();
    }

    public async Task<MapDto> CreateMapAsync(SaveMapRequest request, CancellationToken cancellationToken = default)
    {
        var slug = NormalizeSlug(request.Slug);
        await EnsureSlugIsUniqueAsync<Map>(slug, cancellationToken);
        var map = new Map
        {
            Slug = slug,
            Name = request.Name.Trim(),
            Type = request.Type,
            ImageUrl = request.ImageUrl?.Trim()
        };

        foreach (var season in await GetSeasonsAsync(request.AttachToSeasonIds, cancellationToken))
        {
            season.MapPool.Add(map);
        }

        context.Maps.Add(map);
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(map);
    }

    public async Task<MapDto?> UpdateMapAsync(
        int id,
        SaveMapRequest request,
        CancellationToken cancellationToken = default)
    {
        var map = await context.Maps.SingleOrDefaultAsync(map => map.Id == id, cancellationToken);
        if (map is null)
        {
            return null;
        }

        var slug = NormalizeSlug(request.Slug);
        await EnsureSlugIsUniqueAsync<Map>(slug, cancellationToken, id);
        map.Slug = slug;
        map.Name = request.Name.Trim();
        map.Type = request.Type;
        map.ImageUrl = request.ImageUrl?.Trim();
        await AttachMapToSeasonsAsync(map, request.AttachToSeasonIds, cancellationToken);
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(map);
    }

    public async Task<bool> DeleteMapAsync(int id, CancellationToken cancellationToken = default)
    {
        var map = await context.Maps.SingleOrDefaultAsync(map => map.Id == id, cancellationToken);
        if (map is null)
        {
            return false;
        }

        if (await context.Games.AnyAsync(game => game.MapId == id, cancellationToken))
        {
            throw new ValidationException("A map used in recorded games cannot be deleted.");
        }

        context.Maps.Remove(map);
        await context.SaveChangesAsync(cancellationToken);
        return true;
    }

    public async Task<IReadOnlyList<GameModeDto>> GetGameModesAsync(CancellationToken cancellationToken = default)
    {
        return (await context.GameModes.AsNoTracking().OrderBy(mode => mode.DisplayOrder).ToListAsync(cancellationToken))
            .Select(DtoMapper.ToDto)
            .ToList();
    }

    public async Task<GameModeDto> CreateGameModeAsync(
        SaveGameModeRequest request,
        CancellationToken cancellationToken = default)
    {
        var slug = NormalizeSlug(request.Slug);
        await EnsureSlugIsUniqueAsync<GameMode>(slug, cancellationToken);
        var mode = new GameMode
        {
            Slug = slug,
            Name = request.Name.Trim(),
            TeamSize = request.TeamSize,
            RankSystem = request.RankSystem,
            AllowedQueues = request.AllowedQueues.ToFlags(),
            DisplayOrder = request.DisplayOrder,
            IsActive = request.IsActive
        };

        context.GameModes.Add(mode);
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(mode);
    }

    public async Task<GameModeDto?> UpdateGameModeAsync(
        int id,
        SaveGameModeRequest request,
        CancellationToken cancellationToken = default)
    {
        var mode = await context.GameModes.SingleOrDefaultAsync(mode => mode.Id == id, cancellationToken);
        if (mode is null)
        {
            return null;
        }

        var slug = NormalizeSlug(request.Slug);
        await EnsureSlugIsUniqueAsync<GameMode>(slug, cancellationToken, id);
        mode.Slug = slug;
        mode.Name = request.Name.Trim();
        mode.TeamSize = request.TeamSize;
        mode.RankSystem = request.RankSystem;
        mode.AllowedQueues = request.AllowedQueues.ToFlags();
        mode.DisplayOrder = request.DisplayOrder;
        mode.IsActive = request.IsActive;
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(mode);
    }

    public async Task<bool> DeleteGameModeAsync(int id, CancellationToken cancellationToken = default)
    {
        var mode = await context.GameModes.SingleOrDefaultAsync(mode => mode.Id == id, cancellationToken);
        if (mode is null)
        {
            return false;
        }

        if (await context.Seasons.AnyAsync(season => season.GameModeId == id, cancellationToken))
        {
            throw new ValidationException("A game mode with seasons cannot be deleted.");
        }

        context.GameModes.Remove(mode);
        await context.SaveChangesAsync(cancellationToken);
        return true;
    }

    public async Task<IReadOnlyList<SeasonGroupDto>> GetSeasonGroupsAsync(CancellationToken cancellationToken = default)
    {
        var groups = await context.SeasonGroups
            .AsNoTracking()
            .Include(group => group.Seasons)
            .ThenInclude(season => season.GameMode)
            .OrderByDescending(group => group.StartDate)
            .ToListAsync(cancellationToken);
        return groups.Select(DtoMapper.ToDto).ToList();
    }

    public async Task<SeasonGroupDraftDto> BuildSeasonGroupDraftAsync(CancellationToken cancellationToken = default)
    {
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var modes = await context.GameModes
            .AsNoTracking()
            .Where(mode => mode.IsActive)
            .OrderBy(mode => mode.DisplayOrder)
            .ToListAsync(cancellationToken);
        var drafts = new List<SeasonModeDraftDto>(modes.Count);

        foreach (var mode in modes)
        {
            var previousSeason = await context.Seasons
                .AsNoTracking()
                .Include(season => season.SeasonGroup)
                .Include(season => season.HeroPool)
                .Include(season => season.MapPool)
                .Where(season => season.GameModeId == mode.Id && season.SeasonGroup.StartDate <= today)
                .OrderByDescending(season => season.SeasonGroup.StartDate)
                .FirstOrDefaultAsync(cancellationToken);

            drafts.Add(new SeasonModeDraftDto(
                mode.Id,
                mode.Slug,
                mode.Name,
                true,
                previousSeason?.HeroPool.Select(hero => hero.Id).ToList() ?? [],
                previousSeason?.MapPool.Select(map => map.Id).ToList() ?? []));
        }

        return new SeasonGroupDraftDto(drafts);
    }

    public async Task<SeasonGroupDto> CreateSeasonGroupAsync(
        CreateSeasonGroupRequest request,
        CancellationToken cancellationToken = default)
    {
        if (request.EndDate is not null && request.EndDate < request.StartDate)
        {
            throw new ValidationException("EndDate cannot be earlier than StartDate.");
        }

        var includedSeasons = request.Seasons?.Where(season => season.Include).ToList()
            ?? throw new ValidationException("Seasons cannot be null.");
        if (includedSeasons.Count == 0)
        {
            throw new ValidationException("At least one game mode must be included.");
        }

        if (includedSeasons.Select(season => season.ModeId).Distinct().Count() != includedSeasons.Count)
        {
            throw new ValidationException("A game mode can appear only once in a season group.");
        }

        var modeIds = includedSeasons.Select(season => season.ModeId).ToArray();
        var modes = await context.GameModes
            .Where(mode => modeIds.Contains(mode.Id) && mode.IsActive)
            .ToDictionaryAsync(mode => mode.Id, cancellationToken);
        if (modes.Count != modeIds.Length)
        {
            throw new ValidationException("Every included game mode must exist and be active.");
        }

        var group = new SeasonGroup
        {
            Name = request.Name.Trim(),
            Number = request.Number,
            StartDate = request.StartDate,
            EndDate = request.EndDate
        };

        foreach (var seasonSeed in includedSeasons)
        {
            var heroPool = await GetHeroesByIdsAsync(seasonSeed.HeroIds, cancellationToken);
            var mapPool = await GetMapsByIdsAsync(seasonSeed.MapIds, cancellationToken);
            group.Seasons.Add(new Season
            {
                GameMode = modes[seasonSeed.ModeId],
                HeroPool = heroPool,
                MapPool = mapPool
            });
        }

        context.SeasonGroups.Add(group);
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(group);
    }

    public async Task<SeasonGroupDto?> UpdateSeasonGroupAsync(
        int id,
        UpdateSeasonGroupRequest request,
        CancellationToken cancellationToken = default)
    {
        var group = await context.SeasonGroups
            .Include(group => group.Seasons)
            .ThenInclude(season => season.GameMode)
            .SingleOrDefaultAsync(group => group.Id == id, cancellationToken);
        if (group is null)
        {
            return null;
        }

        if (request.EndDate is not null && request.EndDate < request.StartDate)
        {
            throw new ValidationException("EndDate cannot be earlier than StartDate.");
        }

        group.Name = request.Name.Trim();
        group.Number = request.Number;
        group.StartDate = request.StartDate;
        group.EndDate = request.EndDate;
        await context.SaveChangesAsync(cancellationToken);
        return DtoMapper.ToDto(group);
    }

    public async Task<bool> DeleteSeasonGroupAsync(int id, CancellationToken cancellationToken = default)
    {
        var group = await context.SeasonGroups
            .Include(group => group.Seasons)
            .SingleOrDefaultAsync(group => group.Id == id, cancellationToken);
        if (group is null)
        {
            return false;
        }

        var seasonIds = group.Seasons.Select(season => season.Id).ToArray();
        if (await context.Games.AnyAsync(game => seasonIds.Contains(game.SeasonId), cancellationToken))
        {
            throw new ValidationException("A season group containing recorded games cannot be deleted.");
        }

        context.SeasonGroups.Remove(group);
        await context.SaveChangesAsync(cancellationToken);
        return true;
    }

    public async Task<bool> UpdateSeasonPoolsAsync(
        int seasonId,
        UpdateSeasonPoolsRequest request,
        CancellationToken cancellationToken = default)
    {
        var season = await context.Seasons
            .Include(season => season.HeroPool)
            .Include(season => season.MapPool)
            .SingleOrDefaultAsync(season => season.Id == seasonId, cancellationToken);
        if (season is null)
        {
            return false;
        }

        season.HeroPool = await GetHeroesByIdsAsync(request.HeroIds, cancellationToken);
        season.MapPool = await GetMapsByIdsAsync(request.MapIds, cancellationToken);
        await context.SaveChangesAsync(cancellationToken);
        return true;
    }

    private async Task AttachHeroToSeasonsAsync(
        Hero hero,
        IReadOnlyList<int>? seasonIds,
        CancellationToken cancellationToken)
    {
        foreach (var season in await GetSeasonsAsync(seasonIds, cancellationToken))
        {
            if (season.HeroPool.All(poolHero => poolHero.Id != hero.Id))
            {
                season.HeroPool.Add(hero);
            }
        }
    }

    private async Task AttachMapToSeasonsAsync(
        Map map,
        IReadOnlyList<int>? seasonIds,
        CancellationToken cancellationToken)
    {
        foreach (var season in await GetSeasonsAsync(seasonIds, cancellationToken))
        {
            if (season.MapPool.All(poolMap => poolMap.Id != map.Id))
            {
                season.MapPool.Add(map);
            }
        }
    }

    private async Task<List<Season>> GetSeasonsAsync(
        IReadOnlyList<int>? seasonIds,
        CancellationToken cancellationToken)
    {
        var ids = seasonIds?.Distinct().ToArray() ?? [];
        if (ids.Length == 0)
        {
            return [];
        }

        var seasons = await context.Seasons
            .Include(season => season.HeroPool)
            .Include(season => season.MapPool)
            .Where(season => ids.Contains(season.Id))
            .ToListAsync(cancellationToken);
        if (seasons.Count != ids.Length)
        {
            throw new ValidationException("One or more selected seasons do not exist.");
        }

        return seasons;
    }

    private async Task<List<Hero>> GetHeroesByIdsAsync(
        IReadOnlyList<int> heroIds,
        CancellationToken cancellationToken)
    {
        var ids = heroIds.Distinct().ToArray();
        var heroes = await context.Heroes.Where(hero => ids.Contains(hero.Id)).ToListAsync(cancellationToken);
        if (heroes.Count != ids.Length)
        {
            throw new ValidationException("One or more selected heroes do not exist.");
        }

        return heroes;
    }

    private async Task<List<Map>> GetMapsByIdsAsync(
        IReadOnlyList<int> mapIds,
        CancellationToken cancellationToken)
    {
        var ids = mapIds.Distinct().ToArray();
        var maps = await context.Maps.Where(map => ids.Contains(map.Id)).ToListAsync(cancellationToken);
        if (maps.Count != ids.Length)
        {
            throw new ValidationException("One or more selected maps do not exist.");
        }

        return maps;
    }

    private async Task EnsureSlugIsUniqueAsync<TEntity>(
        string slug,
        CancellationToken cancellationToken,
        int? currentId = null)
        where TEntity : class
    {
        var exists = typeof(TEntity) switch
        {
            var type when type == typeof(Hero) => await context.Heroes
                .AnyAsync(hero => hero.Slug == slug && (currentId == null || hero.Id != currentId), cancellationToken),
            var type when type == typeof(Map) => await context.Maps
                .AnyAsync(map => map.Slug == slug && (currentId == null || map.Id != currentId), cancellationToken),
            var type when type == typeof(GameMode) => await context.GameModes
                .AnyAsync(mode => mode.Slug == slug && (currentId == null || mode.Id != currentId), cancellationToken),
            _ => throw new ArgumentOutOfRangeException(nameof(TEntity))
        };

        if (exists)
        {
            throw new ValidationException($"The slug '{slug}' is already in use.");
        }
    }

    private static string NormalizeSlug(string slug)
    {
        var normalized = slug.Trim().ToLowerInvariant();
        if (normalized.Length is < 1 or > 100 ||
            !Regex.IsMatch(normalized, "^[a-z0-9]+(?:-[a-z0-9]+)*$"))
        {
            throw new ValidationException("Slug must contain lowercase ASCII letters, numbers, and single hyphens.");
        }

        return normalized;
    }
}