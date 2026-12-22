using Business.Contracts;
using DomainModel;
using DomainModel.Types;
using Dto;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;

namespace Business;

public sealed class RankEvolutionBusiness(ICurrentUser currentUser, IGameRepository repository)
    : BaseBusiness(currentUser), IRankEvolutionBusiness
{
    public async Task<SeriesDto> GetEvolutionAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default)
    {
        var games = await GetGamesAsync(seasonId, queue, cancellationToken);
        return new SeriesDto(
            games.Select(game => game.PlayedAt.ToString("O")).ToList(),
            [new SeriesItemDto("Rank score", games.Select(game => (double)game.Rank.Score).ToList())]);
    }

    public async Task<AverageProgressDto> GetAverageProgressAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default)
    {
        var games = await GetGamesAsync(seasonId, queue, cancellationToken);
        List<int> winDeltas = [];
        List<int> lossDeltas = [];

        foreach (var queueGames in games.GroupBy(game => game.Queue))
        {
            var orderedGames = queueGames.OrderBy(game => game.PlayedAt).ToList();
            for (var index = 1; index < orderedGames.Count; index++)
            {
                var previous = orderedGames[index - 1];
                var current = orderedGames[index];
                var delta = current.Rank.Score - previous.Rank.Score;

                if (current.AllyScore > current.EnemyScore)
                {
                    winDeltas.Add(delta);
                }
                else if (current.AllyScore < current.EnemyScore)
                {
                    lossDeltas.Add(delta);
                }
            }
        }

        return new AverageProgressDto(
            winDeltas.Count == 0 ? null : winDeltas.Average(),
            lossDeltas.Count == 0 ? null : lossDeltas.Average());
    }

    private async Task<List<Game>> GetGamesAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken)
    {
        return await repository.ForUser(CurrentUserId, seasonId, queue)
            .OrderBy(game => game.PlayedAt)
            .ToListAsync(cancellationToken);
    }
}