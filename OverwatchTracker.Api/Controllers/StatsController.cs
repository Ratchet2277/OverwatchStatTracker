using Business.Contracts;
using DomainModel.Types;
using Dto;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/stats")]
public sealed class StatsController(
    IWinRateBusiness winRateBusiness,
    IRankEvolutionBusiness rankEvolutionBusiness) : ControllerBase
{
    [HttpGet("winrate/by-hero")]
    public async Task<ActionResult<SeriesDto>> WinRateByHero(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        [FromQuery] Role? role = null,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await winRateBusiness.ByHeroAsync(seasonId, queue, role, cancellationToken));
    }

    [HttpGet("winrate/by-queue")]
    public async Task<ActionResult<SeriesDto>> WinRateByQueue(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await winRateBusiness.ByQueueAsync(seasonId, queue, cancellationToken));
    }

    [HttpGet("winrate/by-weekday")]
    public async Task<ActionResult<SeriesDto>> WinRateByWeekday(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await winRateBusiness.ByWeekdayAsync(seasonId, queue, cancellationToken));
    }

    [HttpGet("winrate/by-hour")]
    public async Task<ActionResult<SeriesDto>> WinRateByHour(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        [FromQuery] DayOfWeek? dayOfWeek = null,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await winRateBusiness.ByHourAsync(seasonId, queue, dayOfWeek, cancellationToken));
    }

    [HttpGet("rank-evolution")]
    public async Task<ActionResult<SeriesDto>> RankEvolution(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await rankEvolutionBusiness.GetEvolutionAsync(seasonId, queue, cancellationToken));
    }

    [HttpGet("average-progress")]
    public async Task<ActionResult<AverageProgressDto>> AverageProgress(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await rankEvolutionBusiness.GetAverageProgressAsync(seasonId, queue, cancellationToken));
    }
}