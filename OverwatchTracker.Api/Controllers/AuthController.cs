using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using DomainModel;
using Dto;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using OverwatchTracker.Api.Auth;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Route("api/auth")]
public sealed class AuthController(
    UserManager<User> userManager,
    ITokenService tokenService,
    IOidcCodeStore oidcCodeStore,
    IConfiguration configuration) : ControllerBase
{
    [HttpGet("config")]
    [AllowAnonymous]
    public ActionResult<AuthConfigDto> GetConfig()
    {
        var localEnabled = configuration.GetValue("Auth:Local:Enabled", true);
        var oidcEnabled = configuration.GetValue("Auth:Oidc:Enabled", false);

        return Ok(new AuthConfigDto(
            localEnabled,
            localEnabled && configuration.GetValue("Auth:Local:AllowRegistration", false),
            oidcEnabled,
            oidcEnabled ? configuration["Auth:Oidc:DisplayName"] : null));
    }

    [HttpPost("register")]
    [AllowAnonymous]
    public async Task<ActionResult<TokenPairDto>> Register(
        RegisterRequest request,
        CancellationToken cancellationToken)
    {
        if (!configuration.GetValue("Auth:Local:Enabled", true) ||
            !configuration.GetValue("Auth:Local:AllowRegistration", false))
        {
            return NotFound();
        }

        var user = new User
        {
            UserName = request.Email,
            Email = request.Email,
            DisplayName = request.DisplayName
        };
        var result = await userManager.CreateAsync(user, request.Password);
        if (!result.Succeeded)
        {
            var problem = new ValidationProblemDetails(new Dictionary<string, string[]>
            {
                ["identity"] = result.Errors.Select(error => error.Description).ToArray()
            });
            return BadRequest(problem);
        }

        return Ok(await tokenService.IssueAsync(user, cancellationToken));
    }

    [HttpPost("login")]
    [AllowAnonymous]
    public async Task<ActionResult<TokenPairDto>> Login(
        LoginRequest request,
        CancellationToken cancellationToken)
    {
        if (!configuration.GetValue("Auth:Local:Enabled", true))
        {
            return NotFound();
        }

        var user = await userManager.FindByEmailAsync(request.Email);
        if (user is null || !await userManager.CheckPasswordAsync(user, request.Password))
        {
            return Unauthorized();
        }

        return Ok(await tokenService.IssueAsync(user, cancellationToken));
    }

    [HttpPost("refresh")]
    [AllowAnonymous]
    public async Task<ActionResult<TokenPairDto>> Refresh(
        RefreshRequest request,
        CancellationToken cancellationToken)
    {
        var tokens = await tokenService.RefreshAsync(request.RefreshToken, cancellationToken);
        return tokens is null ? Unauthorized() : Ok(tokens);
    }

    [HttpPost("logout")]
    [AllowAnonymous]
    public async Task<IActionResult> Logout(LogoutRequest request, CancellationToken cancellationToken)
    {
        await tokenService.RevokeAsync(request.RefreshToken, cancellationToken);
        return NoContent();
    }

    [HttpPost("exchange")]
    [AllowAnonymous]
    public async Task<ActionResult<TokenPairDto>> Exchange(
        ExchangeRequest request,
        CancellationToken cancellationToken)
    {
        if (!configuration.GetValue("Auth:Oidc:Enabled", false))
        {
            return NotFound();
        }

        if (!oidcCodeStore.TryConsume(request.Code, out var userId) || userId is null)
        {
            return Unauthorized();
        }

        var user = await userManager.FindByIdAsync(userId);
        if (user is null)
        {
            return Unauthorized();
        }

        return Ok(await tokenService.IssueAsync(user, cancellationToken));
    }

    [HttpGet("me")]
    [Authorize]
    public async Task<ActionResult<CurrentUserDto>> GetCurrentUser()
    {
        var userId = User.FindFirstValue(JwtRegisteredClaimNames.Sub)
            ?? User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (userId is null)
        {
            return Unauthorized();
        }

        var user = await userManager.FindByIdAsync(userId);
        if (user is null)
        {
            return Unauthorized();
        }

        var roles = await userManager.GetRolesAsync(user);
        return Ok(new CurrentUserDto(user.Id, user.Email ?? string.Empty, user.DisplayName, roles.ToArray()));
    }
}