using System.Linq;
using DomainModel;
using DomainModel.Types;

namespace Repository.Contracts;

public interface IGameRepository : IBaseRepository<Game>
{
    IQueryable<Game> ForUser(string userId, int seasonId, QueueType? queue = null);

    Task<Game?> GetForUserAsync(int id, string userId, CancellationToken cancellationToken = default);

    Task<bool> DeleteForUserAsync(int id, string userId, CancellationToken cancellationToken = default);
}