using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.OpenIdConnect;
using Microsoft.Extensions.Hosting;
using Microsoft.IdentityModel.Protocols.OpenIdConnect;

namespace OverwatchTracker.Api.Auth;

public static class OidcSetup
{
    public const string ExternalScheme = "External";
    public const string OidcScheme = "oidc";

    public static AuthenticationBuilder AddConfiguredOidc(
        this AuthenticationBuilder authentication,
        IConfiguration configuration,
        IHostEnvironment environment)
    {
        var oidc = configuration.GetSection("Auth:Oidc").Get<OidcOptions>() ?? new OidcOptions();
        if (!oidc.Enabled)
        {
            return authentication;
        }

        if (string.IsNullOrWhiteSpace(oidc.Authority) ||
            string.IsNullOrWhiteSpace(oidc.ClientId) ||
            string.IsNullOrWhiteSpace(oidc.ClientSecret))
        {
            throw new InvalidOperationException(
                "Auth:Oidc:Authority, Auth:Oidc:ClientId, and Auth:Oidc:ClientSecret are required when OIDC is enabled.");
        }

        authentication.AddCookie(ExternalScheme, options =>
        {
            options.Cookie.Name = ".OverwatchTracker.External";
            options.Cookie.HttpOnly = true;
            options.Cookie.SameSite = SameSiteMode.Lax;
            options.Cookie.SecurePolicy = CookieSecurePolicy.SameAsRequest;
            options.ExpireTimeSpan = TimeSpan.FromMinutes(5);
            options.SlidingExpiration = false;
        });

        authentication.AddOpenIdConnect(OidcScheme, options =>
        {
            options.SignInScheme = ExternalScheme;
            options.Authority = oidc.Authority;
            options.ClientId = oidc.ClientId;
            options.ClientSecret = oidc.ClientSecret;
            options.CallbackPath = "/api/auth/oidc/signin-oidc";
            options.ResponseType = OpenIdConnectResponseType.Code;
            options.UsePkce = true;
            options.SaveTokens = false;
            options.GetClaimsFromUserInfoEndpoint = true;
            options.MapInboundClaims = false;
            options.RequireHttpsMetadata = !environment.IsDevelopment();
            options.TokenValidationParameters.NameClaimType = "name";
            options.Scope.Clear();
            foreach (var scope in oidc.Scopes.Split(' ', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
                         .Distinct(StringComparer.Ordinal))
            {
                options.Scope.Add(scope);
            }

            options.ClaimActions.MapUniqueJsonKey(ClaimTypes.Email, "email");
            options.ClaimActions.MapUniqueJsonKey("name", "name");
            options.ClaimActions.MapJsonKey(oidc.GroupsClaim, oidc.GroupsClaim);
            options.Events.OnRedirectToIdentityProvider = context =>
            {
                var publicUrl = configuration["App:PublicUrl"];
                if (Uri.TryCreate(publicUrl, UriKind.Absolute, out var publicUri))
                {
                    var callbackUri = new Uri(
                        new Uri(publicUri.ToString().TrimEnd('/') + "/"),
                        options.CallbackPath.Value?.TrimStart('/') ?? "signin-oidc");
                    context.ProtocolMessage.RedirectUri = callbackUri.ToString();
                }

                return Task.CompletedTask;
            };
        });

        return authentication;
    }
}