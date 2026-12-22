using DomainModel;

namespace Repository.Contracts;

public interface IGameModeRepository
{
    Task<IReadOnlyList<GameMode>> GetActiveAsync(CancellationToken cancellationToken = default);
}