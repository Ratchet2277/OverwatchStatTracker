namespace DAL.Seed;

public interface ITrackerSeeder
{
    Task SeedAsync(CancellationToken cancellationToken = default);
}