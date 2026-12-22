using Business.Contracts;
using Dto;
using Repository.Contracts;

namespace Business;

public sealed class SeasonGroupBusiness(ISeasonGroupRepository repository) : ISeasonGroupBusiness
{
    public async Task<IReadOnlyList<SeasonGroupDto>> GetAllAsync(CancellationToken cancellationToken = default)
    {
        var groups = await repository.GetAllAsync(cancellationToken);
        return groups.Select(DtoMapper.ToDto).ToList();
    }
}