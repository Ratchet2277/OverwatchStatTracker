using Business.Contracts;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/squad-members")]
public sealed class SquadMembersController(
    ICurrentUser currentUser,
    ISquadMemberBusiness squadMemberBusiness) : ControllerBase
{
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<string>>> Search(
        [FromQuery] string term = "",
        CancellationToken cancellationToken = default)
    {
        if (currentUser.Id is not { } userId)
        {
            return Unauthorized();
        }

        return Ok(await squadMemberBusiness.SearchAsync(userId, term, cancellationToken: cancellationToken));
    }
}