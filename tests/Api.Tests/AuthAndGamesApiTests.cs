using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using DomainModel.Types;
using Dto;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Testcontainers.PostgreSql;
using Xunit;

namespace Api.Tests;

[CollectionDefinition("api-integration", DisableParallelization = true)]
public sealed class ApiIntegrationCollection { }

[Collection("api-integration")]
public sealed class AuthAndGamesApiTests : IAsyncLifetime
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        Converters = { new JsonStringEnumConverter() }
    };

    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:17-alpine")
        .WithDatabase("overwatch_api_test")
        .WithUsername("postgres")
        .WithPassword("postgres")
        .Build();

    private WebApplicationFactory<Program> _factory = null!;
    private HttpClient _client = null!;

    [Fact]
    public async Task LocalAuthenticationAndGameEndpoints_EnforcePoolsAndOwnership()
    {
        var client = _client;
        await RegisterAsync(client, "first@example.test");
        var config = await client.GetFromJsonAsync<AuthConfigDto>("/api/auth/config", JsonOptions);
        Assert.NotNull(config);
        Assert.True(config.LocalEnabled);
        Assert.True(config.RegistrationEnabled);
        Assert.False(config.OidcEnabled);

        var loginResponse = await client.PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest("first@example.test", "StrongPassword123!"));
        Assert.Equal(HttpStatusCode.OK, loginResponse.StatusCode);
        var loginTokens = await loginResponse.Content.ReadFromJsonAsync<TokenPairDto>(JsonOptions);
        Assert.NotNull(loginTokens);
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", loginTokens.AccessToken);

        var currentUserResponse = await client.GetAsync("/api/auth/me");
        Assert.Equal(HttpStatusCode.OK, currentUserResponse.StatusCode);

        var modes = await client.GetFromJsonAsync<List<GameModeDto>>("/api/modes", JsonOptions);
        Assert.NotNull(modes);
        var fiveVsFiveMode = modes.Single(mode => mode.Slug == "5v5-role-queue");
        var sixVsSixMode = modes.Single(mode => mode.Slug == "6v6-open-queue");
        var stadiumMode = modes.Single(mode => mode.Slug == "stadium");
        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync("/api/modes/999999/seasons/current")).StatusCode);

        var fiveVsFive = await GetCurrentSeasonAsync(client, fiveVsFiveMode.Id);
        var sixVsSix = await GetCurrentSeasonAsync(client, sixVsSixMode.Id);
        var stadium = await GetCurrentSeasonAsync(client, stadiumMode.Id);
        var createGameRequest = new SaveGameRequest(
            fiveVsFive.Id,
            QueueType.Damage,
            fiveVsFive.MapPool[0].Id,
            [fiveVsFive.HeroPool[0].Id],
            [],
            2,
            1,
            false,
            DateTimeOffset.UtcNow,
            new RankInput(2, 5, 65));

        var createdGameResponse = await client.PostAsJsonAsync("/api/games", createGameRequest);
        Assert.Equal(HttpStatusCode.Created, createdGameResponse.StatusCode);
        var createdGame = await createdGameResponse.Content.ReadFromJsonAsync<GameDto>(JsonOptions);
        Assert.NotNull(createdGame);

        var gamePage = await client.GetFromJsonAsync<PagedResult<GameDto>>(
            $"/api/games?seasonId={fiveVsFive.Id}&page=1&pageSize=10",
            JsonOptions);
        Assert.NotNull(gamePage);
        Assert.Equal(1, gamePage.TotalCount);

        var heroWinRate = await client.GetFromJsonAsync<SeriesDto>(
            $"/api/stats/winrate/by-hero?seasonId={fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(heroWinRate);
        Assert.Single(heroWinRate.Labels);
        Assert.Equal(100, heroWinRate.Series[0].Values[0]);

        var queueWinRate = await client.GetFromJsonAsync<SeriesDto>(
            $"/api/stats/winrate/by-queue?seasonId={fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(queueWinRate);
        Assert.Equal("Damage", Assert.Single(queueWinRate.Labels));

        var weekdayWinRate = await client.GetFromJsonAsync<SeriesDto>(
            $"/api/stats/winrate/by-weekday?seasonId={fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(weekdayWinRate);
        Assert.Single(weekdayWinRate.Labels);

        var hourlyWinRate = await client.GetFromJsonAsync<SeriesDto>(
            $"/api/stats/winrate/by-hour?seasonId={fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(hourlyWinRate);
        Assert.Equal(24, hourlyWinRate.Labels.Count);

        var forbiddenQueueRequest = createGameRequest with
        {
            SeasonId = sixVsSix.Id,
            Queue = QueueType.Tank,
            MapId = sixVsSix.MapPool[0].Id,
            HeroIds = [sixVsSix.HeroPool[0].Id]
        };
        var forbiddenQueueResponse = await client.PostAsJsonAsync("/api/games", forbiddenQueueRequest);
        Assert.Equal(HttpStatusCode.BadRequest, forbiddenQueueResponse.StatusCode);

        var stadiumOnlyHero = fiveVsFive.HeroPool
            .First(hero => stadium.HeroPool.All(stadiumHero => stadiumHero.Id != hero.Id));
        var forbiddenHeroRequest = createGameRequest with
        {
            SeasonId = stadium.Id,
            Queue = QueueType.Tank,
            MapId = stadium.MapPool[0].Id,
            HeroIds = [stadiumOnlyHero.Id],
            Rank = new RankInput(0, 5, 50)
        };
        var forbiddenHeroResponse = await client.PostAsJsonAsync("/api/games", forbiddenHeroRequest);
        Assert.Equal(HttpStatusCode.BadRequest, forbiddenHeroResponse.StatusCode);

        var invalidStadiumRankRequest = createGameRequest with
        {
            SeasonId = stadium.Id,
            Queue = QueueType.Tank,
            MapId = stadium.MapPool[0].Id,
            HeroIds = [stadium.HeroPool[0].Id],
            Rank = new RankInput(7, 1, 0)
        };
        var invalidStadiumRankResponse = await client.PostAsJsonAsync("/api/games", invalidStadiumRankRequest);
        Assert.Equal(HttpStatusCode.BadRequest, invalidStadiumRankResponse.StatusCode);

        var evolution = await client.GetFromJsonAsync<SeriesDto>(
            $"/api/stats/rank-evolution?seasonId={fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(evolution);
        Assert.Single(evolution.Labels);
        Assert.Equal(createdGame.Rank.Score, evolution.Series[0].Values[0]);

        var averageProgress = await client.GetFromJsonAsync<AverageProgressDto>(
            $"/api/stats/average-progress?seasonId={fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(averageProgress);
        Assert.Null(averageProgress.AverageWin);
        Assert.Null(averageProgress.AverageLoss);

        Assert.Equal(HttpStatusCode.Forbidden,
            (await client.GetAsync("/api/admin/season-groups/draft")).StatusCode);
        var adminLoginResponse = await client.PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest("admin@example.test", "StrongPassword123!"));
        Assert.Equal(HttpStatusCode.OK, adminLoginResponse.StatusCode);
        var adminTokens = await adminLoginResponse.Content.ReadFromJsonAsync<TokenPairDto>(JsonOptions);
        Assert.NotNull(adminTokens);

        using var adminClient = _factory.CreateClient();
        adminClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", adminTokens.AccessToken);
        var draft = await adminClient.GetFromJsonAsync<SeasonGroupDraftDto>(
            "/api/admin/season-groups/draft",
            JsonOptions);
        Assert.NotNull(draft);
        Assert.Equal(3, draft.Seasons.Count);
        Assert.All(draft.Seasons, modeDraft => Assert.True(modeDraft.Include));

        var groupRequest = new CreateSeasonGroupRequest(
            "Admin Draft",
            7,
            DateOnly.FromDateTime(DateTime.UtcNow.AddDays(1)),
            null,
            [
                new CreateSeasonRequest(fiveVsFiveMode.Id, true,
                    draft.Seasons.Single(mode => mode.ModeId == fiveVsFiveMode.Id).HeroIds,
                    draft.Seasons.Single(mode => mode.ModeId == fiveVsFiveMode.Id).MapIds),
                new CreateSeasonRequest(sixVsSixMode.Id, false, [], []),
                new CreateSeasonRequest(stadiumMode.Id, true,
                    draft.Seasons.Single(mode => mode.ModeId == stadiumMode.Id).HeroIds,
                    draft.Seasons.Single(mode => mode.ModeId == stadiumMode.Id).MapIds)
            ]);
        var groupResponse = await adminClient.PostAsJsonAsync("/api/admin/season-groups", groupRequest);
        Assert.Equal(HttpStatusCode.Created, groupResponse.StatusCode);
        var createdGroup = await groupResponse.Content.ReadFromJsonAsync<SeasonGroupDto>(JsonOptions);
        Assert.NotNull(createdGroup);
        Assert.Equal(2, createdGroup.Seasons.Count);
        Assert.DoesNotContain(createdGroup.Seasons, season => season.GameModeId == sixVsSixMode.Id);

        var newHeroResponse = await adminClient.PostAsJsonAsync(
            "/api/admin/heroes",
            new SaveHeroRequest(
                "admin-test-hero",
                "Admin Test Hero",
                Role.Damage,
                "Flanker",
                null,
                [fiveVsFive.Id, stadium.Id]));
        Assert.Equal(HttpStatusCode.Created, newHeroResponse.StatusCode);
        var newHero = await newHeroResponse.Content.ReadFromJsonAsync<HeroDto>(JsonOptions);
        Assert.NotNull(newHero);

        var newMapResponse = await adminClient.PostAsJsonAsync(
            "/api/admin/maps",
            new SaveMapRequest(
                "admin-test-map",
                "Admin Test Map",
                MapType.Control,
                null,
                [fiveVsFive.Id, stadium.Id]));
        Assert.Equal(HttpStatusCode.Created, newMapResponse.StatusCode);
        var newMap = await newMapResponse.Content.ReadFromJsonAsync<MapDto>(JsonOptions);
        Assert.NotNull(newMap);

        var updatedFiveVsFive = await client.GetFromJsonAsync<SeasonDto>(
            $"/api/seasons/{fiveVsFive.Id}",
            JsonOptions);
        Assert.NotNull(updatedFiveVsFive);
        Assert.Contains(updatedFiveVsFive.HeroPool, hero => hero.Id == newHero.Id);
        Assert.Contains(updatedFiveVsFive.MapPool, map => map.Id == newMap.Id);

        var poolsResponse = await adminClient.PutAsJsonAsync(
            $"/api/admin/seasons/{fiveVsFive.Id}/pools",
            new UpdateSeasonPoolsRequest(
                updatedFiveVsFive.HeroPool.Where(hero => hero.Id != newHero.Id).Select(hero => hero.Id).ToArray(),
                updatedFiveVsFive.MapPool.Where(map => map.Id != newMap.Id).Select(map => map.Id).ToArray()));
        Assert.Equal(HttpStatusCode.NoContent, poolsResponse.StatusCode);

        using var secondClient = _factory.CreateClient();
        var secondUserTokens = await RegisterAsync(secondClient, "second@example.test");
        secondClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue(
            "Bearer",
            secondUserTokens.AccessToken);

        Assert.Equal(HttpStatusCode.NotFound, (await secondClient.GetAsync($"/api/games/{createdGame.Id}")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await secondClient.PutAsJsonAsync(
            $"/api/games/{createdGame.Id}",
            createGameRequest)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await secondClient.DeleteAsync($"/api/games/{createdGame.Id}")).StatusCode);

        var refreshedResponse = await client.PostAsJsonAsync(
            "/api/auth/refresh",
            new RefreshRequest(loginTokens.RefreshToken));
        Assert.Equal(HttpStatusCode.OK, refreshedResponse.StatusCode);
        var refreshedTokens = await refreshedResponse.Content.ReadFromJsonAsync<TokenPairDto>(JsonOptions);
        Assert.NotNull(refreshedTokens);
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.PostAsJsonAsync(
            "/api/auth/refresh",
            new RefreshRequest(loginTokens.RefreshToken))).StatusCode);

        var logoutResponse = await client.PostAsJsonAsync(
            "/api/auth/logout",
            new LogoutRequest(refreshedTokens.RefreshToken));
        Assert.Equal(HttpStatusCode.NoContent, logoutResponse.StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.PostAsJsonAsync(
            "/api/auth/refresh",
            new RefreshRequest(refreshedTokens.RefreshToken))).StatusCode);
    }

    [Fact]
    public async Task LocalAuthenticationDisabled_ReturnsNotFoundForLocalRoutes()
    {
        var (factory, client) = await CreateApiHostAsync(localEnabled: false);
        try
        {
            var config = await client.GetFromJsonAsync<AuthConfigDto>("/api/auth/config", JsonOptions);
            Assert.NotNull(config);
            Assert.False(config.LocalEnabled);
            Assert.False(config.RegistrationEnabled);

            var registerResponse = await client.PostAsJsonAsync(
                "/api/auth/register",
                new RegisterRequest("disabled@example.test", "StrongPassword123!", null));
            var loginResponse = await client.PostAsJsonAsync(
                "/api/auth/login",
                new LoginRequest("disabled@example.test", "StrongPassword123!"));

            Assert.Equal(HttpStatusCode.NotFound, registerResponse.StatusCode);
            Assert.Equal(HttpStatusCode.NotFound, loginResponse.StatusCode);
        }
        finally
        {
            client.Dispose();
            await factory.DisposeAsync();
        }
    }

    [Fact]
    public async Task OpenApiDocumentation_IsConditionalAndDescribesBearerProtectedOperations()
    {
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync("/api/openapi/v1.json")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await _client.GetAsync("/api/swagger/index.html")).StatusCode);

        var (factory, client) = await CreateApiHostAsync(localEnabled: true, openApiEnabled: true);
        try
        {
            var documentResponse = await client.GetAsync("/api/openapi/v1.json");
            Assert.Equal(HttpStatusCode.OK, documentResponse.StatusCode);
            using var document = JsonDocument.Parse(await documentResponse.Content.ReadAsStringAsync());
            Assert.StartsWith("3.0.", document.RootElement.GetProperty("openapi").GetString());

            var bearerScheme = document.RootElement
                .GetProperty("components")
                .GetProperty("securitySchemes")
                .GetProperty("Bearer");
            Assert.Equal("http", bearerScheme.GetProperty("type").GetString());
            Assert.Equal("bearer", bearerScheme.GetProperty("scheme").GetString());
            Assert.Equal("JWT", bearerScheme.GetProperty("bearerFormat").GetString());

            var paths = document.RootElement.GetProperty("paths");
            var securedOperation = paths.GetProperty("/api/games").GetProperty("get");
            Assert.Equal("Bearer", securedOperation.GetProperty("security")[0].EnumerateObject().Single().Name);
            Assert.True(paths.GetProperty("/api/games").GetProperty("post")
                .GetProperty("responses").TryGetProperty("201", out _));
            foreach (var route in new[]
                     {
                         "/api/admin/heroes",
                         "/api/admin/maps",
                         "/api/admin/modes",
                         "/api/admin/season-groups"
                     })
            {
                Assert.True(paths.GetProperty(route).GetProperty("post")
                    .GetProperty("responses").TryGetProperty("201", out _));
            }
            Assert.False(paths.TryGetProperty("/api/admin/development/test-games", out _));

            var anonymousOperation = paths.GetProperty("/api/auth/config").GetProperty("get");
            Assert.False(anonymousOperation.TryGetProperty("security", out _));

            var schemas = document.RootElement.GetProperty("components").GetProperty("schemas");
            var allowedQueues = schemas.GetProperty("GameModeDto").GetProperty("properties").GetProperty("allowedQueues");
            Assert.Equal("array", allowedQueues.GetProperty("type").GetString());
            Assert.Equal(
                "#/components/schemas/QueueType",
                allowedQueues.GetProperty("items").GetProperty("$ref").GetString());
            Assert.Equal("integer", schemas.GetProperty("GameModeDto").GetProperty("properties").GetProperty("id").GetProperty("type").GetString());
            Assert.Equal("string", schemas.GetProperty("QueueType").GetProperty("type").GetString());
            Assert.Equal(
                new[] { "Tank", "Damage", "Support", "Open" },
                schemas.GetProperty("QueueType").GetProperty("enum").EnumerateArray().Select(value => value.GetString()));
            Assert.True(IsNullable(schemas.GetProperty("MapDto").GetProperty("properties").GetProperty("imageUrl")));
            Assert.True(IsNullable(schemas.GetProperty("SeasonSummaryDto").GetProperty("properties").GetProperty("endDate")));
            var averageWin = schemas.GetProperty("AverageProgressDto").GetProperty("properties").GetProperty("averageWin");
            Assert.Equal("number", averageWin.GetProperty("type").GetString());
            Assert.True(IsNullable(averageWin));
            Assert.Equal(
                "number",
                schemas.GetProperty("SeriesItemDto").GetProperty("properties").GetProperty("values")
                    .GetProperty("items").GetProperty("type").GetString());

            var tokens = await RegisterAsync(client, "openapi@example.test");
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", tokens.AccessToken);
            var modesResponse = await client.GetAsync("/api/modes");
            using var modes = JsonDocument.Parse(await modesResponse.Content.ReadAsStringAsync());
            Assert.Equal(HttpStatusCode.OK, modesResponse.StatusCode);
            Assert.Equal(JsonValueKind.Array, modes.RootElement[0].GetProperty("allowedQueues").ValueKind);

            var swaggerResponse = await client.GetAsync("/api/swagger/index.html");
            Assert.Equal(HttpStatusCode.OK, swaggerResponse.StatusCode);
            Assert.Contains("Swagger UI", await swaggerResponse.Content.ReadAsStringAsync());
        }
        finally
        {
            client.Dispose();
            await factory.DisposeAsync();
        }
    }

    [Fact]
    public async Task ConfiguredCorsOrigins_AreAllowed()
    {
        const string allowedOrigin = "http://localhost:5001";
        var (factory, client) = await CreateApiHostAsync(
            localEnabled: true,
            corsAllowedOrigins: allowedOrigin);
        try
        {
            using var request = new HttpRequestMessage(HttpMethod.Options, "/api/auth/config");
            request.Headers.Add("Origin", allowedOrigin);
            request.Headers.Add("Access-Control-Request-Method", "GET");

            var response = await client.SendAsync(request);

            Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
            Assert.Equal(allowedOrigin, Assert.Single(response.Headers.GetValues("Access-Control-Allow-Origin")));
        }
        finally
        {
            client.Dispose();
            await factory.DisposeAsync();
        }
    }

    [Fact]
    public async Task TestGameGeneration_IsAdminOnlyUsesSeasonPoolsAndIsUnavailableOutsideDevelopment()
    {
        using var playerClient = _factory.CreateClient();
        var playerTokens = await RegisterAsync(playerClient, "test-game-player@example.test");
        playerClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", playerTokens.AccessToken);
        Assert.Equal(HttpStatusCode.Forbidden, (await playerClient.GetAsync("/api/admin/development/test-games")).StatusCode);

        using var adminClient = _factory.CreateClient();
        var adminLogin = await adminClient.PostAsJsonAsync(
            "/api/auth/login",
            new LoginRequest("admin@example.test", "StrongPassword123!"));
        Assert.Equal(HttpStatusCode.OK, adminLogin.StatusCode);
        var adminTokens = await adminLogin.Content.ReadFromJsonAsync<TokenPairDto>(JsonOptions);
        Assert.NotNull(adminTokens);
        adminClient.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", adminTokens.AccessToken);
        Assert.Equal(HttpStatusCode.NoContent, (await adminClient.GetAsync("/api/admin/development/test-games")).StatusCode);

        var modes = await adminClient.GetFromJsonAsync<List<GameModeDto>>("/api/modes", JsonOptions);
        Assert.NotNull(modes);
        var stadiumMode = modes.Single(mode => mode.Slug == "stadium");
        var season = await GetCurrentSeasonAsync(adminClient, stadiumMode.Id);
        const int gameCount = 4;
        var createResponse = await adminClient.PostAsync(
            $"/api/admin/development/test-games?seasonId={season.Id}&count={gameCount}&seed=17",
            content: null);
        var createResponseBody = await createResponse.Content.ReadAsStringAsync();
        Assert.True(
            createResponse.StatusCode == HttpStatusCode.Created,
            $"Expected Created, got {createResponse.StatusCode}: {createResponseBody}");

        var gamePage = await adminClient.GetFromJsonAsync<PagedResult<GameDto>>(
            $"/api/games?seasonId={season.Id}&page=1&pageSize={gameCount}",
            JsonOptions);
        Assert.NotNull(gamePage);
        Assert.Equal(gameCount, gamePage.TotalCount);
        Assert.All(gamePage.Items, game =>
        {
            Assert.Contains(season.MapPool, map => map.Id == game.Map.Id);
            Assert.NotEmpty(game.Heroes);
            Assert.All(game.Heroes, hero => Assert.Contains(season.HeroPool, item => item.Id == hero.Id));
            Assert.Contains(game.Queue, stadiumMode.AllowedQueues);
            Assert.InRange(game.Rank.Tier, 0, 6);
            Assert.InRange(game.Rank.Division, 1, 5);
            Assert.InRange(game.Rank.Progress, 0, 100);
            Assert.NotEqual(game.AllyScore, game.EnemyScore);
            Assert.True(game.PlayedAt <= DateTimeOffset.UtcNow);
        });

        var invalidCount = await adminClient.PostAsync(
            $"/api/admin/development/test-games?seasonId={season.Id}&count=501",
            content: null);
        Assert.Equal(HttpStatusCode.BadRequest, invalidCount.StatusCode);
        gamePage = await adminClient.GetFromJsonAsync<PagedResult<GameDto>>(
            $"/api/games?seasonId={season.Id}&page=1&pageSize={gameCount}",
            JsonOptions);
        Assert.NotNull(gamePage);
        Assert.Equal(gameCount, gamePage.TotalCount);

        var (productionFactory, productionClient) = await CreateApiHostAsync(
            localEnabled: true,
            hostingEnvironment: "Production");
        try
        {
            var productionLogin = await productionClient.PostAsJsonAsync(
                "/api/auth/login",
                new LoginRequest("admin@example.test", "StrongPassword123!"));
            Assert.Equal(HttpStatusCode.OK, productionLogin.StatusCode);
            var productionTokens = await productionLogin.Content.ReadFromJsonAsync<TokenPairDto>(JsonOptions);
            Assert.NotNull(productionTokens);
            productionClient.DefaultRequestHeaders.Authorization =
                new AuthenticationHeaderValue("Bearer", productionTokens.AccessToken);

            Assert.Equal(
                HttpStatusCode.NotFound,
                (await productionClient.GetAsync("/api/admin/development/test-games")).StatusCode);
            Assert.Equal(
                HttpStatusCode.NotFound,
                (await productionClient.PostAsync(
                    $"/api/admin/development/test-games?seasonId={season.Id}&count=1",
                    content: null)).StatusCode);
        }
        finally
        {
            productionClient.Dispose();
            await productionFactory.DisposeAsync();
        }
    }

    public async Task InitializeAsync()
    {
        await _postgres.StartAsync();
        (_factory, _client) = await CreateApiHostAsync(localEnabled: true);
    }

    public async Task DisposeAsync()
    {
        _client.Dispose();
        await _factory.DisposeAsync();
        await _postgres.DisposeAsync();
    }

    private static async Task<TokenPairDto> RegisterAsync(HttpClient client, string email)
    {
        var response = await client.PostAsJsonAsync(
            "/api/auth/register",
            new RegisterRequest(email, "StrongPassword123!", "Integration Test"));
        var responseBody = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.OK, $"Registration failed: {response.StatusCode}: {responseBody}");
        return JsonSerializer.Deserialize<TokenPairDto>(responseBody, JsonOptions)!;
    }

    private async Task<(WebApplicationFactory<Program> Factory, HttpClient Client)> CreateApiHostAsync(
        bool localEnabled,
        bool openApiEnabled = false,
        string? corsAllowedOrigins = null,
        string hostingEnvironment = "Development")
    {
        var environment = new Dictionary<string, string>
        {
            ["ConnectionStrings__TrackerDB"] = _postgres.GetConnectionString(),
            ["Database__AutoMigrate"] = "true",
            ["Database__Seed"] = "true",
            ["OpenApi__Enabled"] = openApiEnabled.ToString(),
            ["Cors__AllowedOrigins"] = corsAllowedOrigins ?? string.Empty,
            ["Auth__Local__Enabled"] = localEnabled.ToString(),
            ["Auth__Local__AllowRegistration"] = "true",
            ["Auth__Admin__Email"] = "admin@example.test",
            ["Auth__Admin__Password"] = "StrongPassword123!",
            ["Auth__Oidc__Enabled"] = "false",
            ["Auth__Jwt__SigningKey"] = "test-signing-key-that-is-at-least-32-bytes-long",
            ["Auth__Jwt__Issuer"] = "OverwatchTrackerTests",
            ["Auth__Jwt__AccessTokenMinutes"] = "15",
            ["Auth__Jwt__RefreshTokenDays"] = "30"
        };
        var previousEnvironment = environment.Keys.ToDictionary(
            key => key,
            Environment.GetEnvironmentVariable);

        foreach (var (key, value) in environment)
        {
            Environment.SetEnvironmentVariable(key, value);
        }

        var factory = new WebApplicationFactory<Program>()
            .WithWebHostBuilder(builder => builder.UseEnvironment(hostingEnvironment));
        try
        {
            return (factory, factory.CreateClient());
        }
        catch
        {
            await factory.DisposeAsync();
            throw;
        }
        finally
        {
            foreach (var (key, value) in previousEnvironment)
            {
                Environment.SetEnvironmentVariable(key, value);
            }
        }
    }

    private async Task<SeasonDto> GetCurrentSeasonAsync(HttpClient client, int modeId)
    {
        var response = await client.GetAsync($"/api/modes/{modeId}/seasons/current");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<SeasonDto>(JsonOptions))!;
    }

    private static bool IsNullable(JsonElement schema) =>
        schema.TryGetProperty("nullable", out var nullable) && nullable.GetBoolean()
        || schema.TryGetProperty("type", out var type)
        && (type.ValueKind == JsonValueKind.Array
            ? type.EnumerateArray().Any(item => item.GetString() == "null")
            : type.GetString() == "null");
}