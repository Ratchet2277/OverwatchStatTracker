using DomainModel;

namespace Repository.Contracts;

public interface ISeasonGroupRepository
{
    Task<IReadOnlyList<SeasonGroup>> GetAllAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Season>> GetSeasonsByModeAsync(
        int modeId,
        CancellationToken cancellationToken = default);

    Task<Season?> GetCurrentSeasonAsync(
        int modeId,
        DateOnly today,
        CancellationToken cancellationToken = default);

    Task<Season?> GetByIdAsync(int seasonId, CancellationToken cancellationToken = default);

    Task<Season?> GetForGameAsync(int seasonId, CancellationToken cancellationToken = default);
}