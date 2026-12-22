using Dto;

namespace Business.Contracts;

public interface ISeasonGroupBusiness
{
    Task<IReadOnlyList<SeasonGroupDto>> GetAllAsync(CancellationToken cancellationToken = default);
}