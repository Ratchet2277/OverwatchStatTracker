using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using DomainModel;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.IdentityModel.Tokens;
using OverwatchTracker.Api.Auth;

namespace OverwatchTracker.Api.Controllers;

[ApiController]
[Route("api/auth/oidc")]
public sealed class OidcController(
    UserManager<User> userManager,
    RoleManager<IdentityRole> roleManager,
    IOidcCodeStore codeStore,
    IConfiguration configuration) : ControllerBase
{
    [HttpGet("challenge")]
    [AllowAnonymous]
    public IActionResult StartChallenge([FromQuery] string redirectUri)
    {
        if (!configuration.GetValue("Auth:Oidc:Enabled", false))
        {
            return NotFound();
        }

        if (!AllowedRedirectUriValidator.IsAllowed(configuration, redirectUri))
        {
            return BadRequest("redirectUri is not allowed.");
        }

        var properties = new AuthenticationProperties { RedirectUri = "/api/auth/oidc/callback" };
        properties.Items["allowed_redirect_uri"] = redirectUri;
        return Challenge(properties, OidcSetup.OidcScheme);
    }

    [HttpGet("callback")]
    [AllowAnonymous]
    public async Task<IActionResult> Callback()
    {
        if (!configuration.GetValue("Auth:Oidc:Enabled", false))
        {
            return NotFound();
        }

        var externalAuthentication = await HttpContext.AuthenticateAsync(OidcSetup.ExternalScheme);
        if (!externalAuthentication.Succeeded || externalAuthentication.Principal is null)
        {
            return Unauthorized();
        }

        var principal = externalAuthentication.Principal;
        var redirectUri = externalAuthentication.Properties is not null &&
                          externalAuthentication.Properties.Items.TryGetValue("allowed_redirect_uri", out var storedRedirectUri)
            ? storedRedirectUri
            : null;
        if (!AllowedRedirectUriValidator.IsAllowed(configuration, redirectUri))
        {
            await HttpContext.SignOutAsync(OidcSetup.ExternalScheme);
            return BadRequest("redirectUri is not allowed.");
        }

        var providerKey = principal.FindFirstValue(JwtRegisteredClaimNames.Sub)
            ?? principal.FindFirstValue(ClaimTypes.NameIdentifier);
        if (string.IsNullOrWhiteSpace(providerKey))
        {
            await HttpContext.SignOutAsync(OidcSetup.ExternalScheme);
            return BadRequest("The OIDC identity has no subject claim.");
        }

        var user = await userManager.FindByLoginAsync(OidcSetup.OidcScheme, providerKey);
        var email = principal.FindFirstValue(JwtRegisteredClaimNames.Email)
            ?? principal.FindFirstValue(ClaimTypes.Email);
        var emailVerified = bool.TryParse(principal.FindFirstValue("email_verified"), out var verified) && verified;
        if (user is null)
        {
            if (emailVerified && !string.IsNullOrWhiteSpace(email))
            {
                user = await userManager.FindByEmailAsync(email);
            }

            user ??= await CreateExternalUserAsync(principal, email, emailVerified);
            var loginResult = await userManager.AddLoginAsync(
                user,
                new UserLoginInfo(OidcSetup.OidcScheme, providerKey, configuration["Auth:Oidc:DisplayName"]));
            if (!loginResult.Succeeded)
            {
                await HttpContext.SignOutAsync(OidcSetup.ExternalScheme);
                return Conflict(new ProblemDetails
                {
                    Title = "Unable to link the OIDC login.",
                    Detail = string.Join("; ", loginResult.Errors.Select(error => error.Description))
                });
            }
        }

        await SynchronizeAdminRoleAsync(user, principal);
        await HttpContext.SignOutAsync(OidcSetup.ExternalScheme);

        var code = Base64UrlEncoder.Encode(RandomNumberGenerator.GetBytes(32));
        codeStore.Store(code, user.Id);
        return Redirect(QueryHelpers.AddQueryString(redirectUri!, "code", code));
    }

    private async Task<User> CreateExternalUserAsync(ClaimsPrincipal principal, string? email, bool emailVerified)
    {
        var user = new User
        {
            UserName = $"oidc_{Guid.NewGuid():N}",
            Email = email,
            EmailConfirmed = emailVerified,
            DisplayName = principal.FindFirstValue("name")
                ?? principal.FindFirstValue("preferred_username")
                ?? email
        };
        var result = await userManager.CreateAsync(user);
        if (!result.Succeeded)
        {
            throw new InvalidOperationException(
                $"Unable to create the OIDC user: {string.Join("; ", result.Errors.Select(error => error.Description))}");
        }

        return user;
    }

    private async Task SynchronizeAdminRoleAsync(User user, ClaimsPrincipal principal)
    {
        if (!await roleManager.RoleExistsAsync("Admin"))
        {
            var createRoleResult = await roleManager.CreateAsync(new IdentityRole("Admin"));
            if (!createRoleResult.Succeeded)
            {
                throw new InvalidOperationException(
                    $"Unable to create the Admin role: {string.Join("; ", createRoleResult.Errors.Select(error => error.Description))}");
            }
        }

        var groupsClaim = configuration["Auth:Oidc:GroupsClaim"] ?? "groups";
        var adminGroup = configuration["Auth:Oidc:AdminGroup"];
        var isAdmin = !string.IsNullOrWhiteSpace(adminGroup) && principal
            .FindAll(groupsClaim)
            .Any(group => string.Equals(group.Value, adminGroup, StringComparison.OrdinalIgnoreCase));

        if (isAdmin && !await userManager.IsInRoleAsync(user, "Admin"))
        {
            var addRoleResult = await userManager.AddToRoleAsync(user, "Admin");
            if (!addRoleResult.Succeeded)
            {
                throw new InvalidOperationException(
                    $"Unable to assign the Admin role: {string.Join("; ", addRoleResult.Errors.Select(error => error.Description))}");
            }
        }
        else if (!isAdmin && await userManager.IsInRoleAsync(user, "Admin"))
        {
            var removeRoleResult = await userManager.RemoveFromRoleAsync(user, "Admin");
            if (!removeRoleResult.Succeeded)
            {
                throw new InvalidOperationException(
                    $"Unable to remove the Admin role: {string.Join("; ", removeRoleResult.Errors.Select(error => error.Description))}");
            }
        }
    }
}