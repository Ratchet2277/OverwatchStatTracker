using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace DAL;

public class TrackerContextFactory : IDesignTimeDbContextFactory<TrackerContext>
{
    public TrackerContext CreateDbContext(string[] args)
    {
        var connectionString = Environment.GetEnvironmentVariable("ConnectionStrings__TrackerDB");
        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException(
                "Set the ConnectionStrings__TrackerDB environment variable to use EF Core design-time commands.");
        }

        var options = new DbContextOptionsBuilder<TrackerContext>()
            .UseNpgsql(connectionString)
            .Options;

        return new TrackerContext(options);
    }
}