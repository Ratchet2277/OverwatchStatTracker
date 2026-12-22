using DomainModel.Types;
using Dto;

namespace Business.Contracts;

public interface IRankEvolutionBusiness
{
    Task<SeriesDto> GetEvolutionAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default);

    Task<AverageProgressDto> GetAverageProgressAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default);
}