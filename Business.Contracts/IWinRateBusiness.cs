using DomainModel.Types;
using Dto;

namespace Business.Contracts;

public interface IWinRateBusiness
{
    Task<SeriesDto> ByHeroAsync(
        int seasonId,
        QueueType? queue,
        Role? role = null,
        CancellationToken cancellationToken = default);

    Task<SeriesDto> ByQueueAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default);

    Task<SeriesDto> ByWeekdayAsync(
        int seasonId,
        QueueType? queue,
        CancellationToken cancellationToken = default);

    Task<SeriesDto> ByHourAsync(
        int seasonId,
        QueueType? queue,
        DayOfWeek? dayOfWeek = null,
        CancellationToken cancellationToken = default);
}