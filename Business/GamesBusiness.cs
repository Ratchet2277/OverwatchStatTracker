using System.ComponentModel.DataAnnotations;
using Business.Contracts;
using DomainModel;
using DomainModel.Types;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;
using Dto;

namespace Business;

public sealed class GamesBusiness(
    ICurrentUser currentUser,
    IGameRepository repository,
    ISeasonGroupRepository seasonRepository,
    ISquadMemberBusiness squadMemberBusiness)
    : BaseBusiness(currentUser), IGameBusiness
{
    public async Task<PagedResult<GameDto>> GetGamesAsync(
        int seasonId,
        QueueType? queue,
        int page = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        if (page < 1 || pageSize is < 1 or > 100)
        {
            throw new ValidationException("Page must be positive and pageSize must be between 1 and 100.");
        }

        var query = repository.ForUser(CurrentUserId, seasonId, queue);
        var totalCount = await query.CountAsync(cancellationToken);
        var games = await query
            .OrderByDescending(game => game.PlayedAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(cancellationToken);

        return new PagedResult<GameDto>(games.Select(DtoMapper.ToDto).ToList(), totalCount, page, pageSize);
    }

    public async Task<GameDto?> GetAsync(int id, CancellationToken cancellationToken = default)
    {
        var game = await repository.GetForUserAsync(id, CurrentUserId, cancellationToken);
        return game is null ? null : DtoMapper.ToDto(game);
    }

    public async Task<GameDto> AddAsync(SaveGameRequest request, CancellationToken cancellationToken = default)
    {
        var game = await BuildGameAsync(request, cancellationToken);
        await repository.Add(game);
        return DtoMapper.ToDto(game);
    }

    public async Task<GameDto?> UpdateAsync(
        int id,
        SaveGameRequest request,
        CancellationToken cancellationToken = default)
    {
        var existingGame = await repository.GetForUserAsync(id, CurrentUserId, cancellationToken);
        if (existingGame is null)
        {
            return null;
        }

        var updatedGame = await BuildGameAsync(request, cancellationToken);
        existingGame.SeasonId = updatedGame.SeasonId;
        existingGame.Season = updatedGame.Season;
        existingGame.Queue = updatedGame.Queue;
        existingGame.MapId = updatedGame.MapId;
        existingGame.Map = updatedGame.Map;
        existingGame.Heroes = updatedGame.Heroes;
        existingGame.SquadMembers = updatedGame.SquadMembers;
        existingGame.AllyScore = updatedGame.AllyScore;
        existingGame.EnemyScore = updatedGame.EnemyScore;
        existingGame.IsPlacement = updatedGame.IsPlacement;
        existingGame.PlayedAt = updatedGame.PlayedAt;
        existingGame.Rank = updatedGame.Rank;

        await repository.Update(existingGame);
        return DtoMapper.ToDto(existingGame);
    }

    public Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default) =>
        repository.DeleteForUserAsync(id, CurrentUserId, cancellationToken);

    private async Task<Game> BuildGameAsync(SaveGameRequest request, CancellationToken cancellationToken)
    {
        if (request.HeroIds is null || request.HeroIds.Count == 0)
        {
            throw new ValidationException("At least one hero must be selected.");
        }

        if (request.SquadMembers is null)
        {
            throw new ValidationException("Squad member names cannot be null.");
        }

        if (request.SquadMembers.Any(name => name is null || name.Trim().Length > 50))
        {
            throw new ValidationException("Squad member names must be 50 characters or fewer.");
        }

        if (request.PlayedAt == default)
        {
            throw new ValidationException("PlayedAt must be specified.");
        }

        if (request.Rank is null)
        {
            throw new ValidationException("Rank must be specified.");
        }

        var season = await seasonRepository.GetForGameAsync(request.SeasonId, cancellationToken)
            ?? throw new ValidationException("The selected season does not exist.");
        var queueFlag = ToQueueFlag(request.Queue);
        if (queueFlag == QueueFlags.None || (season.GameMode.AllowedQueues & queueFlag) == 0)
        {
            throw new ValidationException("The selected queue is not allowed for this game mode.");
        }

        var rank = new Rank(request.Rank.Tier, request.Rank.Division, request.Rank.Progress);
        if (!rank.IsValidFor(season.GameMode.RankSystem))
        {
            throw new ValidationException("The rank is outside the bounds for this game mode.");
        }

        var heroIds = request.HeroIds.Distinct().ToHashSet();
        var heroes = season.HeroPool.Where(hero => heroIds.Contains(hero.Id)).ToList();
        if (heroes.Count != heroIds.Count)
        {
            throw new ValidationException("Every selected hero must belong to the season pool.");
        }

        var map = season.MapPool.SingleOrDefault(map => map.Id == request.MapId)
            ?? throw new ValidationException("The selected map does not belong to the season pool.");
        var squadMembers = await squadMemberBusiness.GetOrCreateAsync(
            CurrentUserId,
            request.SquadMembers,
            cancellationToken);

        return new Game
        {
            UserId = CurrentUserId,
            SeasonId = season.Id,
            Season = season,
            Queue = request.Queue,
            MapId = map.Id,
            Map = map,
            Heroes = heroes,
            SquadMembers = squadMembers.ToList(),
            AllyScore = request.AllyScore,
            EnemyScore = request.EnemyScore,
            IsPlacement = request.IsPlacement,
            PlayedAt = request.PlayedAt.ToUniversalTime(),
            Rank = rank
        };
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