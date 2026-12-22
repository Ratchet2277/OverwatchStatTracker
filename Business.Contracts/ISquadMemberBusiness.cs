using DomainModel;

namespace Business.Contracts;

public interface ISquadMemberBusiness
{
    Task<IReadOnlyList<SquadMember>> GetOrCreateAsync(
        string userId,
        IReadOnlyList<string> names,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> SearchAsync(
        string userId,
        string term,
        int limit = 10,
        CancellationToken cancellationToken = default);
}