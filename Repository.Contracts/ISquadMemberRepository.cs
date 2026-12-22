using DomainModel;

namespace Repository.Contracts;

public interface ISquadMemberRepository
{
    Task<IReadOnlyList<SquadMember>> GetOrCreateForUserAsync(
        string userId,
        IReadOnlyList<string> names,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> SearchForUserAsync(
        string userId,
        string term,
        int limit,
        CancellationToken cancellationToken = default);
}