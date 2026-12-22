using Business.Contracts;
using Dto;
using Repository.Contracts;

namespace Business;

public sealed class GameModeBusiness(IGameModeRepository repository) : IGameModeBusiness
{
    public async Task<IReadOnlyList<GameModeDto>> GetActiveAsync(CancellationToken cancellationToken = default)
    {
        var modes = await repository.GetActiveAsync(cancellationToken);
        return modes.Select(DtoMapper.ToDto).ToList();
    }
}