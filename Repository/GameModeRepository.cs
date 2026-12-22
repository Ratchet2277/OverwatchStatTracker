using DAL;
using DomainModel;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;

namespace Repository;

public sealed class GameModeRepository(TrackerContext context)
    : BaseRepository<GameMode>(context), IGameModeRepository
{
    public async Task<IReadOnlyList<GameMode>> GetActiveAsync(CancellationToken cancellationToken = default)
    {
        return await Context.GameModes
            .AsNoTracking()
            .Where(mode => mode.IsActive)
            .OrderBy(mode => mode.DisplayOrder)
            .ToListAsync(cancellationToken);
    }
}