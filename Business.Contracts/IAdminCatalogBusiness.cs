using Dto;

namespace Business.Contracts;

public interface IAdminCatalogBusiness
{
    Task<IReadOnlyList<HeroDto>> GetHeroesAsync(CancellationToken cancellationToken = default);
    Task<HeroDto> CreateHeroAsync(SaveHeroRequest request, CancellationToken cancellationToken = default);
    Task<HeroDto?> UpdateHeroAsync(int id, SaveHeroRequest request, CancellationToken cancellationToken = default);
    Task<bool> DeleteHeroAsync(int id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<MapDto>> GetMapsAsync(CancellationToken cancellationToken = default);
    Task<MapDto> CreateMapAsync(SaveMapRequest request, CancellationToken cancellationToken = default);
    Task<MapDto?> UpdateMapAsync(int id, SaveMapRequest request, CancellationToken cancellationToken = default);
    Task<bool> DeleteMapAsync(int id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<GameModeDto>> GetGameModesAsync(CancellationToken cancellationToken = default);
    Task<GameModeDto> CreateGameModeAsync(SaveGameModeRequest request, CancellationToken cancellationToken = default);
    Task<GameModeDto?> UpdateGameModeAsync(int id, SaveGameModeRequest request, CancellationToken cancellationToken = default);
    Task<bool> DeleteGameModeAsync(int id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<SeasonGroupDto>> GetSeasonGroupsAsync(CancellationToken cancellationToken = default);
    Task<SeasonGroupDraftDto> BuildSeasonGroupDraftAsync(CancellationToken cancellationToken = default);
    Task<SeasonGroupDto> CreateSeasonGroupAsync(
        CreateSeasonGroupRequest request,
        CancellationToken cancellationToken = default);
    Task<SeasonGroupDto?> UpdateSeasonGroupAsync(
        int id,
        UpdateSeasonGroupRequest request,
        CancellationToken cancellationToken = default);
    Task<bool> DeleteSeasonGroupAsync(int id, CancellationToken cancellationToken = default);
    Task<bool> UpdateSeasonPoolsAsync(
        int seasonId,
        UpdateSeasonPoolsRequest request,
        CancellationToken cancellationToken = default);
}