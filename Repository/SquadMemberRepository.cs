using DAL;
using DomainModel;
using Microsoft.EntityFrameworkCore;
using Repository.Contracts;

namespace Repository;

public class SquadMemberRepository(TrackerContext context)
    : BaseRepository<SquadMember>(context), ISquadMemberRepository
{
    public async Task<IReadOnlyList<SquadMember>> GetOrCreateForUserAsync(
        string userId,
        IReadOnlyList<string> names,
        CancellationToken cancellationToken = default)
    {
        var normalizedNames = names
            .Where(name => !string.IsNullOrWhiteSpace(name))
            .Select(name => name.Trim())
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToList();

        if (normalizedNames.Count == 0)
        {
            return [];
        }

        var existingMembers = await Context.SquadMembers
            .Include(member => member.MainUser)
            .Where(member => member.MainUser.Id == userId && normalizedNames.Contains(member.Name))
            .ToListAsync(cancellationToken);
        var existingNames = existingMembers
            .Select(member => member.Name)
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        var missingNames = normalizedNames.Where(name => !existingNames.Contains(name)).ToList();
        if (missingNames.Count == 0)
        {
            return existingMembers;
        }

        var user = await Context.Users.SingleOrDefaultAsync(user => user.Id == userId, cancellationToken)
            ?? throw new InvalidOperationException("The current user was not found.");
        var newMembers = missingNames
            .Select(name => new SquadMember { Name = name, MainUser = user })
            .ToList();

        Context.SquadMembers.AddRange(newMembers);
        await Context.SaveChangesAsync(cancellationToken);
        return existingMembers.Concat(newMembers).ToList();
    }

    public async Task<IReadOnlyList<string>> SearchForUserAsync(
        string userId,
        string term,
        int limit,
        CancellationToken cancellationToken = default)
    {
        var search = Context.SquadMembers
            .AsNoTracking()
            .Where(member => member.MainUser.Id == userId);

        if (!string.IsNullOrWhiteSpace(term))
        {
            search = search.Where(member => member.Name.Contains(term));
        }

        return await search
            .Select(member => member.Name)
            .Distinct()
            .OrderBy(name => name)
            .Take(Math.Clamp(limit, 1, 50))
            .ToListAsync(cancellationToken);
    }
}