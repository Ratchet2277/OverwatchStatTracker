using DAL;
using DAL.Seed;
using DomainModel;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace OverwatchTracker.Api.Infrastructure;

public static class DatabaseInitializer
{
    public static async Task InitializeAsync(
        IServiceProvider services,
        IConfiguration configuration,
        CancellationToken cancellationToken = default)
    {
        await using var scope = services.CreateAsyncScope();
        var scopedServices = scope.ServiceProvider;
        var context = scopedServices.GetRequiredService<TrackerContext>();

        if (configuration.GetValue("Database:AutoMigrate", true))
        {
            await context.Database.MigrateAsync(cancellationToken);
        }

        if (configuration.GetValue("Database:Seed", true))
        {
            await scopedServices.GetRequiredService<ITrackerSeeder>().SeedAsync(cancellationToken);
        }

        await EnsureAdminAsync(scopedServices, configuration);
    }

    private static async Task EnsureAdminAsync(IServiceProvider services, IConfiguration configuration)
    {
        var roleManager = services.GetRequiredService<RoleManager<IdentityRole>>();
        if (!await roleManager.RoleExistsAsync("Admin"))
        {
            var roleResult = await roleManager.CreateAsync(new IdentityRole("Admin"));
            if (!roleResult.Succeeded)
            {
                throw new InvalidOperationException(
                    $"Unable to create the Admin role: {string.Join("; ", roleResult.Errors.Select(error => error.Description))}");
            }
        }

        if (!configuration.GetValue("Auth:Local:Enabled", true))
        {
            return;
        }

        var email = configuration["Auth:Admin:Email"];
        var password = configuration["Auth:Admin:Password"];
        if (string.IsNullOrWhiteSpace(email) && string.IsNullOrWhiteSpace(password))
        {
            return;
        }

        if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(password))
        {
            throw new InvalidOperationException(
                "Both Auth:Admin:Email and Auth:Admin:Password must be configured to bootstrap the local admin.");
        }

        var userManager = services.GetRequiredService<UserManager<User>>();
        var admin = await userManager.FindByEmailAsync(email);
        if (admin is null)
        {
            admin = new User
            {
                UserName = email,
                Email = email,
                DisplayName = email
            };

            var createResult = await userManager.CreateAsync(admin, password);
            if (!createResult.Succeeded)
            {
                throw new InvalidOperationException(
                    $"Unable to create the bootstrap admin: {string.Join("; ", createResult.Errors.Select(error => error.Description))}");
            }
        }

        if (!await userManager.IsInRoleAsync(admin, "Admin"))
        {
            var roleResult = await userManager.AddToRoleAsync(admin, "Admin");
            if (!roleResult.Succeeded)
            {
                throw new InvalidOperationException(
                    $"Unable to assign the Admin role: {string.Join("; ", roleResult.Errors.Select(error => error.Description))}");
            }
        }
    }
}