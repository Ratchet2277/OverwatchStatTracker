using Business.Contracts;
using Dto;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/modes")]
public sealed class ModesController(
    IGameModeBusiness gameModeBusiness,
    ISeasonBusiness seasonBusiness) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<GameModeDto>>> GetModes(CancellationToken cancellationToken)
    {
        return Ok(await gameModeBusiness.GetActiveAsync(cancellationToken));
    }

    [HttpGet("{modeId:int}/seasons")]
    public async Task<ActionResult<IReadOnlyList<SeasonSummaryDto>>> GetSeasons(
        int modeId,
        CancellationToken cancellationToken)
    {
        return Ok(await seasonBusiness.GetSeasonsByModeAsync(modeId, cancellationToken));
    }

    [HttpGet("{modeId:int}/seasons/current")]
    public async Task<ActionResult<SeasonDto>> GetCurrentSeason(
        int modeId,
        CancellationToken cancellationToken)
    {
        var season = await seasonBusiness.GetCurrentSeasonAsync(
            modeId,
            DateOnly.FromDateTime(DateTime.UtcNow),
            cancellationToken);
        return season is null ? NotFound() : Ok(season);
    }
}