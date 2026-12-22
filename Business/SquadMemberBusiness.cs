using Business.Contracts;
using Repository.Contracts;

namespace Business;

public sealed class SquadMemberBusiness(ISquadMemberRepository repository) : ISquadMemberBusiness
{
    public Task<IReadOnlyList<DomainModel.SquadMember>> GetOrCreateAsync(
        string userId,
        IReadOnlyList<string> names,
        CancellationToken cancellationToken = default) =>
        repository.GetOrCreateForUserAsync(userId, names, cancellationToken);

    public Task<IReadOnlyList<string>> SearchAsync(
        string userId,
        string term,
        int limit = 10,
        CancellationToken cancellationToken = default) =>
        repository.SearchForUserAsync(userId, term, limit, cancellationToken);
}