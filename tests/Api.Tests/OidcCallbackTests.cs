using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using DAL;
using DAL.Seed;
using DomainModel;
using Dto;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Controllers;
using Microsoft.AspNetCore.Routing;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using OverwatchTracker.Api.Auth;
using OverwatchTracker.Api.Controllers;
using OverwatchTracker.Api.Infrastructure;
using Testcontainers.PostgreSql;
using Xunit;

namespace Api.Tests;

public sealed class OidcCallbackTests : IAsyncLifetime
{
    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:17-alpine")
        .WithDatabase("overwatch_oidc_test")
        .WithUsername("postgres")
        .WithPassword("postgres")
        .Build();

    private ServiceProvider _services = null!;
    private IConfiguration _configuration = null!;

    [Fact]
    public async Task Callback_SynchronizesAdminAndExchangesCodeOnlyOnce()
    {
        var oidcController = CreateOidcController();
        Assert.IsType<BadRequestObjectResult>(oidcController.StartChallenge("https://attacker.example/callback"));

        var challenge = Assert.IsType<ChallengeResult>(
            oidcController.StartChallenge("https://client.example.test/auth"));
        Assert.Equal(OidcSetup.OidcScheme, Assert.Single(challenge.AuthenticationSchemes));
        Assert.Equal("/api/auth/oidc/callback", challenge.Properties?.RedirectUri);

        var simulatedAuthentication = _services.GetRequiredService<SimulatedAuthenticationService>();
        simulatedAuthentication.SetPrincipal(CreatePrincipal(includeAdminGroup: true), "https://client.example.test/auth");
        var callbackResult = Assert.IsType<RedirectResult>(await oidcController.Callback());
        var code = QueryHelpers.ParseQuery(new Uri(callbackResult.Url!).Query)["code"].ToString();
        Assert.False(string.IsNullOrWhiteSpace(code));

        var userManager = _services.GetRequiredService<UserManager<User>>();
        var roleManager = _services.GetRequiredService<RoleManager<IdentityRole>>();
        var user = await userManager.FindByLoginAsync(OidcSetup.OidcScheme, "external-subject");
        Assert.NotNull(user);
        Assert.True(await roleManager.RoleExistsAsync("Admin"));
        Assert.True(await userManager.IsInRoleAsync(user, "Admin"));

        var authController = new AuthController(
            userManager,
            _services.GetRequiredService<ITokenService>(),
            _services.GetRequiredService<IOidcCodeStore>(),
            _configuration);
        var exchangeResult = await authController.Exchange(new ExchangeRequest(code), CancellationToken.None);
        var tokenPair = Assert.IsType<TokenPairDto>(Assert.IsType<OkObjectResult>(exchangeResult.Result).Value);
        Assert.False(string.IsNullOrWhiteSpace(tokenPair.AccessToken));

        var secondExchange = await authController.Exchange(new ExchangeRequest(code), CancellationToken.None);
        Assert.IsType<UnauthorizedResult>(secondExchange.Result);

        simulatedAuthentication.SetPrincipal(CreatePrincipal(includeAdminGroup: false), "https://client.example.test/auth");
        var nonAdminCallback = Assert.IsType<RedirectResult>(await oidcController.Callback());
        Assert.False(string.IsNullOrWhiteSpace(nonAdminCallback.Url));
        Assert.False(await userManager.IsInRoleAsync(user, "Admin"));

        simulatedAuthentication.SetPrincipal(CreatePrincipal(includeAdminGroup: true), "https://attacker.example/callback");
        Assert.IsType<BadRequestObjectResult>(await oidcController.Callback());
    }

    public async Task InitializeAsync()
    {
        await _postgres.StartAsync();
        _configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["Database:AutoMigrate"] = "true",
                ["Database:Seed"] = "true",
                ["Auth:Local:Enabled"] = "false",
                ["Auth:Oidc:Enabled"] = "true",
                ["Auth:Oidc:GroupsClaim"] = "groups",
                ["Auth:Oidc:AdminGroup"] = "tracker-admin",
                ["Auth:AllowedRedirectUris:0"] = "https://client.example.test/auth",
                ["Auth:Jwt:SigningKey"] = "test-signing-key-that-is-at-least-32-bytes-long",
                ["Auth:Jwt:Issuer"] = "OidcTests"
            })
            .Build();

        var services = new ServiceCollection();
        services.AddLogging();
        services.AddMemoryCache();
        services.AddDbContext<TrackerContext>(options =>
            options.UseNpgsql(_postgres.GetConnectionString(), postgres => postgres.EnableRetryOnFailure()));
        services.AddIdentityCore<User>(options => options.SignIn.RequireConfirmedAccount = false)
            .AddRoles<IdentityRole>()
            .AddEntityFrameworkStores<TrackerContext>();
        services.Configure<JwtOptions>(_configuration.GetSection("Auth:Jwt"));
        services.AddScoped<ITokenService, TokenService>();
        services.AddScoped<ITrackerSeeder, TrackerSeeder>();
        services.AddSingleton<IOidcCodeStore, OidcCodeStore>();
        services.AddSingleton<SimulatedAuthenticationService>();
        services.AddSingleton<IAuthenticationService>(provider =>
            provider.GetRequiredService<SimulatedAuthenticationService>());
        _services = services.BuildServiceProvider();

        await DatabaseInitializer.InitializeAsync(_services, _configuration);
    }

    public async Task DisposeAsync()
    {
        await _services.DisposeAsync();
        await _postgres.DisposeAsync();
    }

    private OidcController CreateOidcController()
    {
        var httpContext = new DefaultHttpContext { RequestServices = _services };
        return new OidcController(
            _services.GetRequiredService<UserManager<User>>(),
            _services.GetRequiredService<RoleManager<IdentityRole>>(),
            _services.GetRequiredService<IOidcCodeStore>(),
            _configuration)
        {
            ControllerContext = new ControllerContext(
                new ActionContext(httpContext, new RouteData(), new ControllerActionDescriptor()))
        };
    }

    private static ClaimsPrincipal CreatePrincipal(bool includeAdminGroup)
    {
        List<Claim> claims =
        [
            new(JwtRegisteredClaimNames.Sub, "external-subject"),
            new(JwtRegisteredClaimNames.Email, "oidc-admin@example.test"),
            new("email_verified", "true"),
            new("name", "OIDC Test User")
        ];
        if (includeAdminGroup)
        {
            claims.Add(new Claim("groups", "tracker-admin"));
        }

        return new ClaimsPrincipal(new ClaimsIdentity(claims, OidcSetup.OidcScheme));
    }

    private sealed class SimulatedAuthenticationService : IAuthenticationService
    {
        private AuthenticationTicket? _ticket;

        public void SetPrincipal(ClaimsPrincipal principal, string redirectUri)
        {
            var properties = new AuthenticationProperties();
            properties.Items["allowed_redirect_uri"] = redirectUri;
            _ticket = new AuthenticationTicket(principal, properties, OidcSetup.ExternalScheme);
        }

        public Task<AuthenticateResult> AuthenticateAsync(HttpContext context, string? scheme)
        {
            if (scheme == OidcSetup.ExternalScheme && _ticket is not null)
            {
                return Task.FromResult(AuthenticateResult.Success(_ticket));
            }

            return Task.FromResult(AuthenticateResult.NoResult());
        }

        public Task ChallengeAsync(HttpContext context, string? scheme, AuthenticationProperties? properties) =>
            Task.CompletedTask;

        public Task ForbidAsync(HttpContext context, string? scheme, AuthenticationProperties? properties) =>
            Task.CompletedTask;

        public Task SignInAsync(
            HttpContext context,
            string? scheme,
            ClaimsPrincipal principal,
            AuthenticationProperties? properties) => Task.CompletedTask;

        public Task SignOutAsync(HttpContext context, string? scheme, AuthenticationProperties? properties) =>
            Task.CompletedTask;
    }
}