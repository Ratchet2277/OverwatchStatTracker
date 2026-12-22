using System.Globalization;
using DAL;
using Microsoft.EntityFrameworkCore;

namespace OverwatchTracker.Api.Infrastructure;

public static class TestGameCommand
{
    private const string Usage = "Usage: generate-test-games --email <email> --season-id <id> [--count <1-500>] [--seed <integer>]";

    public static bool IsCommand(string[] args) =>
        args.Length > 0 && string.Equals(args[0], "generate-test-games", StringComparison.OrdinalIgnoreCase);

    public static async Task<int> RunAsync(string[] args)
    {
        var builder = WebApplication.CreateBuilder(Array.Empty<string>());
        if (!builder.Environment.IsDevelopment())
        {
            Console.Error.WriteLine("The test-game command is available only in the Development environment.");
            return 2;
        }

        if (args.Length == 1 && args[0] == "--help")
        {
            Console.WriteLine(Usage);
            return 0;
        }

        try
        {
            var options = ParseOptions(args);
            var connectionString = builder.Configuration.GetConnectionString("TrackerDB")
                ?? throw new InvalidOperationException("ConnectionStrings:TrackerDB must be configured.");
            builder.Services.AddDbContext<TrackerContext>(dbOptions =>
                dbOptions.UseNpgsql(connectionString, postgres => postgres.EnableRetryOnFailure()));
            builder.Services.AddScoped<TestGameGenerator>();

            await using var app = builder.Build();
            await using var scope = app.Services.CreateAsyncScope();
            var context = scope.ServiceProvider.GetRequiredService<TrackerContext>();
            var user = await context.Users.SingleOrDefaultAsync(value =>
                value.NormalizedEmail == options.Email.ToUpperInvariant());
            if (user is null)
            {
                throw new InvalidOperationException($"No user with email '{options.Email}' exists.");
            }

            var generator = scope.ServiceProvider.GetRequiredService<TestGameGenerator>();
            var createdCount = await generator.GenerateForUserAsync(
                user.Id,
                options.SeasonId,
                options.Count,
                options.Seed);
            Console.WriteLine($"Created {createdCount} test games for {options.Email} in season {options.SeasonId}.");
            return 0;
        }
        catch (Exception exception)
        {
            Console.Error.WriteLine($"Unable to generate test games: {exception.Message}");
            Console.Error.WriteLine(Usage);
            return 1;
        }
    }

    private static CommandOptions ParseOptions(string[] args)
    {
        var values = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        for (var index = 0; index < args.Length; index += 2)
        {
            if (!args[index].StartsWith("--", StringComparison.Ordinal)
                || index + 1 >= args.Length
                || !values.TryAdd(args[index], args[index + 1]))
            {
                throw new ArgumentException("Command options must be unique name/value pairs.");
            }
        }

        if (values.Keys.Any(key => key is not "--email" and not "--season-id" and not "--count" and not "--seed"))
        {
            throw new ArgumentException("An unknown command option was provided.");
        }

        if (!values.TryGetValue("--email", out var email) || string.IsNullOrWhiteSpace(email))
        {
            throw new ArgumentException("The --email option is required.");
        }

        if (!values.TryGetValue("--season-id", out var seasonIdText)
            || !int.TryParse(seasonIdText, NumberStyles.Integer, CultureInfo.InvariantCulture, out var seasonId))
        {
            throw new ArgumentException("The --season-id option must be a positive integer.");
        }

        var count = 20;
        if (values.TryGetValue("--count", out var countText)
            && !int.TryParse(countText, NumberStyles.Integer, CultureInfo.InvariantCulture, out count))
        {
            throw new ArgumentException("The --count option must be an integer.");
        }

        int? seed = null;
        if (values.TryGetValue("--seed", out var seedText))
        {
            if (!int.TryParse(seedText, NumberStyles.Integer, CultureInfo.InvariantCulture, out var parsedSeed))
            {
                throw new ArgumentException("The --seed option must be an integer.");
            }

            seed = parsedSeed;
        }

        return new CommandOptions(email.Trim(), seasonId, count, seed);
    }

    private sealed record CommandOptions(string Email, int SeasonId, int Count, int? Seed);
}