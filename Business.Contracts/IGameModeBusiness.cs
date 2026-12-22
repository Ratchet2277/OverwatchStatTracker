using Dto;

namespace Business.Contracts;

public interface IGameModeBusiness
{
    Task<IReadOnlyList<GameModeDto>> GetActiveAsync(CancellationToken cancellationToken = default);
}