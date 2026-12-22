using Business.Contracts;
using Dto;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/seasons")]
public sealed class SeasonsController(ISeasonBusiness seasonBusiness) : ControllerBase
{
    [HttpGet("{id:int}")]
    public async Task<ActionResult<SeasonDto>> Get(int id, CancellationToken cancellationToken)
    {
        var season = await seasonBusiness.GetSeasonAsync(id, cancellationToken);
        return season is null ? NotFound() : Ok(season);
    }
}