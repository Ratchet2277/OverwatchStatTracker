using Business.Contracts;
using Dto;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using OverwatchTracker.Api.Infrastructure;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Authorize(Roles = "Admin")]
[Route("api/admin")]
public sealed class AdminCatalogController(
    IAdminCatalogBusiness adminCatalogBusiness,
    TestGameGenerator testGameGenerator,
    ICurrentUser currentUser,
    IWebHostEnvironment environment) : ControllerBase
{
    [HttpGet("development/test-games")]
    [ApiExplorerSettings(IgnoreApi = true)]
    public IActionResult GetTestGameGeneratorAvailability() =>
        environment.IsDevelopment() ? NoContent() : NotFound();

    [HttpPost("development/test-games")]
    [ApiExplorerSettings(IgnoreApi = true)]
    public async Task<IActionResult> GenerateTestGames(
        [FromQuery] int seasonId,
        [FromQuery] int count = 20,
        [FromQuery] int? seed = null,
        CancellationToken cancellationToken = default)
    {
        if (!environment.IsDevelopment())
        {
            return NotFound();
        }

        if (currentUser.Id is not { Length: > 0 } userId)
        {
            return Unauthorized();
        }

        var createdCount = await testGameGenerator.GenerateForUserAsync(
            userId,
            seasonId,
            count,
            seed,
            cancellationToken);
        return StatusCode(StatusCodes.Status201Created, new { createdCount, seasonId });
    }
    [HttpGet("heroes")]
    public async Task<ActionResult<IReadOnlyList<HeroDto>>> GetHeroes(CancellationToken cancellationToken)
    {
        return Ok(await adminCatalogBusiness.GetHeroesAsync(cancellationToken));
    }

    [HttpPost("heroes")]
    [ProducesResponseType(typeof(HeroDto), StatusCodes.Status201Created)]
    public async Task<ActionResult<HeroDto>> CreateHero(
        SaveHeroRequest request,
        CancellationToken cancellationToken)
    {
        var hero = await adminCatalogBusiness.CreateHeroAsync(request, cancellationToken);
        return Created("/api/admin/heroes", hero);
    }

    [HttpPut("heroes/{id:int}")]
    public async Task<ActionResult<HeroDto>> UpdateHero(
        int id,
        SaveHeroRequest request,
        CancellationToken cancellationToken)
    {
        var hero = await adminCatalogBusiness.UpdateHeroAsync(id, request, cancellationToken);
        return hero is null ? NotFound() : Ok(hero);
    }

    [HttpDelete("heroes/{id:int}")]
    public async Task<IActionResult> DeleteHero(int id, CancellationToken cancellationToken)
    {
        return await adminCatalogBusiness.DeleteHeroAsync(id, cancellationToken) ? NoContent() : NotFound();
    }

    [HttpGet("maps")]
    public async Task<ActionResult<IReadOnlyList<MapDto>>> GetMaps(CancellationToken cancellationToken)
    {
        return Ok(await adminCatalogBusiness.GetMapsAsync(cancellationToken));
    }

    [HttpPost("maps")]
    [ProducesResponseType(typeof(MapDto), StatusCodes.Status201Created)]
    public async Task<ActionResult<MapDto>> CreateMap(
        SaveMapRequest request,
        CancellationToken cancellationToken)
    {
        var map = await adminCatalogBusiness.CreateMapAsync(request, cancellationToken);
        return Created("/api/admin/maps", map);
    }

    [HttpPut("maps/{id:int}")]
    public async Task<ActionResult<MapDto>> UpdateMap(
        int id,
        SaveMapRequest request,
        CancellationToken cancellationToken)
    {
        var map = await adminCatalogBusiness.UpdateMapAsync(id, request, cancellationToken);
        return map is null ? NotFound() : Ok(map);
    }

    [HttpDelete("maps/{id:int}")]
    public async Task<IActionResult> DeleteMap(int id, CancellationToken cancellationToken)
    {
        return await adminCatalogBusiness.DeleteMapAsync(id, cancellationToken) ? NoContent() : NotFound();
    }

    [HttpGet("modes")]
    public async Task<ActionResult<IReadOnlyList<GameModeDto>>> GetGameModes(CancellationToken cancellationToken)
    {
        return Ok(await adminCatalogBusiness.GetGameModesAsync(cancellationToken));
    }

    [HttpPost("modes")]
    [ProducesResponseType(typeof(GameModeDto), StatusCodes.Status201Created)]
    public async Task<ActionResult<GameModeDto>> CreateGameMode(
        SaveGameModeRequest request,
        CancellationToken cancellationToken)
    {
        var mode = await adminCatalogBusiness.CreateGameModeAsync(request, cancellationToken);
        return Created("/api/admin/modes", mode);
    }

    [HttpPut("modes/{id:int}")]
    public async Task<ActionResult<GameModeDto>> UpdateGameMode(
        int id,
        SaveGameModeRequest request,
        CancellationToken cancellationToken)
    {
        var mode = await adminCatalogBusiness.UpdateGameModeAsync(id, request, cancellationToken);
        return mode is null ? NotFound() : Ok(mode);
    }

    [HttpDelete("modes/{id:int}")]
    public async Task<IActionResult> DeleteGameMode(int id, CancellationToken cancellationToken)
    {
        return await adminCatalogBusiness.DeleteGameModeAsync(id, cancellationToken) ? NoContent() : NotFound();
    }

    [HttpGet("season-groups")]
    public async Task<ActionResult<IReadOnlyList<SeasonGroupDto>>> GetSeasonGroups(
        CancellationToken cancellationToken)
    {
        return Ok(await adminCatalogBusiness.GetSeasonGroupsAsync(cancellationToken));
    }

    [HttpGet("season-groups/draft")]
    public async Task<ActionResult<SeasonGroupDraftDto>> BuildSeasonGroupDraft(CancellationToken cancellationToken)
    {
        return Ok(await adminCatalogBusiness.BuildSeasonGroupDraftAsync(cancellationToken));
    }

    [HttpPost("season-groups")]
    [ProducesResponseType(typeof(SeasonGroupDto), StatusCodes.Status201Created)]
    public async Task<ActionResult<SeasonGroupDto>> CreateSeasonGroup(
        CreateSeasonGroupRequest request,
        CancellationToken cancellationToken)
    {
        var group = await adminCatalogBusiness.CreateSeasonGroupAsync(request, cancellationToken);
        return Created("/api/admin/season-groups", group);
    }

    [HttpPut("season-groups/{id:int}")]
    public async Task<ActionResult<SeasonGroupDto>> UpdateSeasonGroup(
        int id,
        UpdateSeasonGroupRequest request,
        CancellationToken cancellationToken)
    {
        var group = await adminCatalogBusiness.UpdateSeasonGroupAsync(id, request, cancellationToken);
        return group is null ? NotFound() : Ok(group);
    }

    [HttpDelete("season-groups/{id:int}")]
    public async Task<IActionResult> DeleteSeasonGroup(int id, CancellationToken cancellationToken)
    {
        return await adminCatalogBusiness.DeleteSeasonGroupAsync(id, cancellationToken) ? NoContent() : NotFound();
    }

    [HttpPut("seasons/{id:int}/pools")]
    public async Task<IActionResult> UpdateSeasonPools(
        int id,
        UpdateSeasonPoolsRequest request,
        CancellationToken cancellationToken)
    {
        return await adminCatalogBusiness.UpdateSeasonPoolsAsync(id, request, cancellationToken)
            ? NoContent()
            : NotFound();
    }
}