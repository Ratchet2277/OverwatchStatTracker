using DAL;
using DAL.Seed;
using DomainModel;
using DomainModel.Types;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using OverwatchTracker.Api.Infrastructure;
using Testcontainers.PostgreSql;
using Xunit;

namespace Api.Tests;

public sealed class DatabaseInitializationTests : IAsyncLifetime
{
    private readonly PostgreSqlContainer _postgres = new PostgreSqlBuilder("postgres:17-alpine")
        .WithDatabase("overwatch_tracker_test")
        .WithUsername("postgres")
        .WithPassword("postgres")
        .Build();

    [Fact]
    public async Task InitializeAsync_MigratesSeedsAndPreservesAdminChanges()
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["Database:AutoMigrate"] = "true",
                ["Database:Seed"] = "true",
                ["Auth:Local:Enabled"] = "true",
                ["Auth:Admin:Email"] = "admin@example.test",
                ["Auth:Admin:Password"] = "StrongPassword123!"
            })
            .Build();

        await using var services = CreateServices();
        await DatabaseInitializer.InitializeAsync(services, configuration);

        await using (var scope = services.CreateAsyncScope())
        {
            var context = scope.ServiceProvider.GetRequiredService<TrackerContext>();
            var heroes = await context.Heroes.AsNoTracking().ToListAsync();
            var maps = await context.Maps.AsNoTracking().ToListAsync();
            var modes = await context.GameModes.AsNoTracking().ToListAsync();
            var group = await context.SeasonGroups
                .Include(seasonGroup => seasonGroup.Seasons)
                .ThenInclude(season => season.HeroPool)
                .Include(seasonGroup => seasonGroup.Seasons)
                .ThenInclude(season => season.MapPool)
                .Include(seasonGroup => seasonGroup.Seasons)
                .ThenInclude(season => season.GameMode)
                .SingleAsync();

            Assert.Equal(55, heroes.Count);
            Assert.Equal(40, maps.Count);
            Assert.Equal(2, maps.Count(map => map.Type == MapType.PayloadRace));
            Assert.Equal(Role.Support, heroes.Single(hero => hero.Slug == "sombra").Role);
            Assert.Equal(Role.Tank, heroes.Single(hero => hero.Slug == "doomfist").Role);
            Assert.Equal(Role.Damage, heroes.Single(hero => hero.Slug == "cassidy").Role);
            Assert.Equal(Role.Damage, heroes.Single(hero => hero.Slug == "hudson").Role);
            Assert.DoesNotContain(heroes, hero => hero.Name == "McCree");
            Assert.Equal(3, modes.Count);
            Assert.Equal("Saison 6 (2026) – Chasing Shadows", group.Name);
            Assert.Equal(new DateOnly(2026, 12, 8), group.StartDate);
            Assert.Equal(3, group.Seasons.Count);

            var fiveVsFive = group.Seasons.Single(season => season.GameMode.Slug == "5v5-role-queue");
            var sixVsSix = group.Seasons.Single(season => season.GameMode.Slug == "6v6-open-queue");
            var stadium = group.Seasons.Single(season => season.GameMode.Slug == "stadium");
            Assert.Equal(55, fiveVsFive.HeroPool.Count);
            Assert.Equal(31, fiveVsFive.MapPool.Count);
            Assert.Equal(55, sixVsSix.HeroPool.Count);
            Assert.Equal(31, sixVsSix.MapPool.Count);
            Assert.Equal(33, stadium.HeroPool.Count);
            Assert.Equal(9, stadium.MapPool.Count);

            var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
            var userManager = scope.ServiceProvider.GetRequiredService<UserManager<User>>();
            Assert.True(await roleManager.RoleExistsAsync("Admin"));
            var admin = await userManager.FindByEmailAsync("admin@example.test");
            Assert.NotNull(admin);
            Assert.True(await userManager.IsInRoleAsync(admin, "Admin"));

            var ana = await context.Heroes.SingleAsync(hero => hero.Slug == "ana");
            ana.Name = "Admin-edited Ana";
            await context.SaveChangesAsync();
        }

        await DatabaseInitializer.InitializeAsync(services, configuration);

        await using var verificationScope = services.CreateAsyncScope();
        var verificationContext = verificationScope.ServiceProvider.GetRequiredService<TrackerContext>();
        Assert.Equal(55, await verificationContext.Heroes.CountAsync());
        Assert.Equal(3, await verificationContext.Seasons.CountAsync());
        Assert.Equal("Admin-edited Ana", await verificationContext.Heroes
            .Where(hero => hero.Slug == "ana")
            .Select(hero => hero.Name)
            .SingleAsync());
    }

    public async Task InitializeAsync() => await _postgres.StartAsync();

    public async Task DisposeAsync() => await _postgres.DisposeAsync();

    private ServiceProvider CreateServices()
    {
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddDbContext<TrackerContext>(options =>
            options.UseNpgsql(_postgres.GetConnectionString(), postgres => postgres.EnableRetryOnFailure()));
        services.AddIdentityCore<User>(options => options.SignIn.RequireConfirmedAccount = false)
            .AddRoles<IdentityRole>()
            .AddEntityFrameworkStores<TrackerContext>();
        services.AddScoped<ITrackerSeeder, TrackerSeeder>();

        return services.BuildServiceProvider();
    }
}