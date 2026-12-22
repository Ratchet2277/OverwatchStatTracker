namespace DomainModel;

public class Season
{
    public int Id { get; set; }
    public int SeasonGroupId { get; set; }
    public int GameModeId { get; set; }
    public SeasonGroup SeasonGroup { get; set; } = null!;
    public GameMode GameMode { get; set; } = null!;
    public List<Hero> HeroPool { get; set; } = [];
    public List<Map> MapPool { get; set; } = [];
    public List<Game> Games { get; set; } = [];
}