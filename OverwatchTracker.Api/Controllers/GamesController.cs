using Business.Contracts;
using DomainModel.Types;
using Dto;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/games")]
public sealed class GamesController(IGameBusiness gameBusiness) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<PagedResult<GameDto>>> GetGames(
        [FromQuery] int seasonId,
        [FromQuery] QueueType? queue = null,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        if (seasonId < 1)
        {
            return BadRequest("seasonId must be positive.");
        }

        return Ok(await gameBusiness.GetGamesAsync(seasonId, queue, page, pageSize, cancellationToken));
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<GameDto>> Get(int id, CancellationToken cancellationToken)
    {
        var game = await gameBusiness.GetAsync(id, cancellationToken);
        return game is null ? NotFound() : Ok(game);
    }

    [HttpPost]
    [ProducesResponseType(typeof(GameDto), StatusCodes.Status201Created)]
    public async Task<ActionResult<GameDto>> Add(
        SaveGameRequest request,
        CancellationToken cancellationToken)
    {
        var game = await gameBusiness.AddAsync(request, cancellationToken);
        return CreatedAtAction(nameof(Get), new { id = game.Id }, game);
    }

    [HttpPut("{id:int}")]
    public async Task<ActionResult<GameDto>> Update(
        int id,
        SaveGameRequest request,
        CancellationToken cancellationToken)
    {
        var game = await gameBusiness.UpdateAsync(id, request, cancellationToken);
        return game is null ? NotFound() : Ok(game);
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id, CancellationToken cancellationToken)
    {
        return await gameBusiness.DeleteAsync(id, cancellationToken) ? NoContent() : NotFound();
    }
}