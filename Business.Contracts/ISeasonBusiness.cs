using Dto;

namespace Business.Contracts;

public interface ISeasonBusiness
{
    Task<IReadOnlyList<SeasonSummaryDto>> GetSeasonsByModeAsync(
        int modeId,
        CancellationToken cancellationToken = default);

    Task<SeasonDto?> GetCurrentSeasonAsync(
        int modeId,
        DateOnly today,
        CancellationToken cancellationToken = default);

    Task<SeasonDto?> GetSeasonAsync(int seasonId, CancellationToken cancellationToken = default);
}