using DomainModel.Types;

namespace DomainModel;

public class Hero
{
    public int Id { get; set; }
    public required string Slug { get; set; }
    public required string Name { get; set; }
    public Role Role { get; set; }
    public string? SubRole { get; set; }
    public string? ImageUrl { get; set; }
    public List<Season> Seasons { get; set; } = [];
    public List<Game> Games { get; set; } = [];
}