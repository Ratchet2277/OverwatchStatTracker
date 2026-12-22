using System.Linq;
using System.Threading.Tasks;
using DAL;
using DomainModel;
using DomainModel.Types;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;

namespace Repository;

public class GameRepository(TrackerContext context) : BaseRepository<Game>(context), IGameRepository
{
    public async Task<Game?> Get(int id)
    {
        return await Context.Games.FindAsync(id);
    }

    public async Task Add(Game game)
    {
        Context.Games.Add(game);
        await Context.SaveChangesAsync();
    }

    public async Task Update(Game game)
    {
        Context.Games.Update(game);
        await Context.SaveChangesAsync();
    }


    public IQueryable<Game> ForUser(string userId, int seasonId, QueueType? queue = null)
    {
        IQueryable<Game> query = Context.Games
            .AsNoTracking()
            .Where(game => game.UserId == userId && game.SeasonId == seasonId)
            .Include(game => game.Map)
            .Include(game => game.Heroes)
            .Include(game => game.SquadMembers)
            .AsSplitQuery();

        if (queue is not null)
        {
            query = query.Where(game => game.Queue == queue);
        }

        return query;
    }

    public async Task<Game?> GetForUserAsync(int id, string userId, CancellationToken cancellationToken = default)
    {
        return await Context.Games
            .Include(game => game.Map)
            .Include(game => game.Heroes)
            .Include(game => game.SquadMembers)
            .SingleOrDefaultAsync(
                game => game.Id == id && game.UserId == userId,
                cancellationToken);
    }

    public async Task<bool> DeleteForUserAsync(int id, string userId, CancellationToken cancellationToken = default)
    {
        var game = await GetForUserAsync(id, userId, cancellationToken);
        if (game is null)
        {
            return false;
        }

        Context.Games.Remove(game);
        await Context.SaveChangesAsync(cancellationToken);
        return true;
    }
}