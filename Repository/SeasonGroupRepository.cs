using DAL;
using DomainModel;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;

namespace Repository;

public sealed class SeasonGroupRepository(TrackerContext context)
    : BaseRepository<SeasonGroup>(context), ISeasonGroupRepository
{
    public async Task<IReadOnlyList<SeasonGroup>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        return await Context.SeasonGroups
            .AsNoTracking()
            .Include(group => group.Seasons)
            .ThenInclude(season => season.GameMode)
            .OrderByDescending(group => group.StartDate)
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<Season>> GetSeasonsByModeAsync(
        int modeId,
        CancellationToken cancellationToken = default)
    {
        return await Context.Seasons
            .AsNoTracking()
            .Include(season => season.SeasonGroup)
            .Include(season => season.GameMode)
            .Where(season => season.GameModeId == modeId)
            .OrderByDescending(season => season.SeasonGroup.StartDate)
            .ToListAsync(cancellationToken);
    }

    public async Task<Season?> GetCurrentSeasonAsync(
        int modeId,
        DateOnly today,
        CancellationToken cancellationToken = default)
    {
        return await Context.Seasons
            .AsNoTracking()
            .Include(season => season.SeasonGroup)
            .Include(season => season.GameMode)
            .Include(season => season.HeroPool)
            .Include(season => season.MapPool)
            .Where(season => season.GameModeId == modeId && season.SeasonGroup.StartDate <= today)
            .OrderByDescending(season => season.SeasonGroup.StartDate)
            .FirstOrDefaultAsync(cancellationToken);
    }

    public async Task<Season?> GetByIdAsync(int seasonId, CancellationToken cancellationToken = default)
    {
        return await Context.Seasons
            .AsNoTracking()
            .Include(season => season.SeasonGroup)
            .Include(season => season.GameMode)
            .Include(season => season.HeroPool)
            .Include(season => season.MapPool)
            .SingleOrDefaultAsync(season => season.Id == seasonId, cancellationToken);
    }

    public async Task<Season?> GetForGameAsync(int seasonId, CancellationToken cancellationToken = default)
    {
        return await Context.Seasons
            .Include(season => season.SeasonGroup)
            .Include(season => season.GameMode)
            .Include(season => season.HeroPool)
            .Include(season => season.MapPool)
            .SingleOrDefaultAsync(season => season.Id == seasonId, cancellationToken);
    }
}