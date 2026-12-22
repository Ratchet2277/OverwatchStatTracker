using DomainModel.Types;
using Dto;

namespace Business.Contracts;

public interface IGameBusiness
{
    Task<PagedResult<GameDto>> GetGamesAsync(
        int seasonId,
        QueueType? queue,
        int page = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default);

    Task<GameDto?> GetAsync(int id, CancellationToken cancellationToken = default);

    Task<GameDto> AddAsync(SaveGameRequest request, CancellationToken cancellationToken = default);

    Task<GameDto?> UpdateAsync(int id, SaveGameRequest request, CancellationToken cancellationToken = default);

    Task<bool> DeleteAsync(int id, CancellationToken cancellationToken = default);
}