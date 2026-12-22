using Business.Contracts;
using Dto;
using Repository.Contracts;

namespace Business;

public sealed class SeasonBusiness(ISeasonGroupRepository repository) : ISeasonBusiness
{
    public async Task<IReadOnlyList<SeasonSummaryDto>> GetSeasonsByModeAsync(
        int modeId,
        CancellationToken cancellationToken = default)
    {
        var seasons = await repository.GetSeasonsByModeAsync(modeId, cancellationToken);
        return seasons.Select(DtoMapper.ToSummaryDto).ToList();
    }

    public async Task<SeasonDto?> GetCurrentSeasonAsync(
        int modeId,
        DateOnly today,
        CancellationToken cancellationToken = default)
    {
        var season = await repository.GetCurrentSeasonAsync(modeId, today, cancellationToken);
        return season is null ? null : DtoMapper.ToDto(season);
    }

    public async Task<SeasonDto?> GetSeasonAsync(int seasonId, CancellationToken cancellationToken = default)
    {
        var season = await repository.GetByIdAsync(seasonId, cancellationToken);
        return season is null ? null : DtoMapper.ToDto(season);
    }
}