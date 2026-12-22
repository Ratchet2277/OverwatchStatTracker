using DomainModel.Types;

namespace DomainModel;

public class GameMode
{
    public int Id { get; set; }
    public required string Slug { get; set; }
    public required string Name { get; set; }
    public int TeamSize { get; set; }
    public RankSystem RankSystem { get; set; }
    public QueueFlags AllowedQueues { get; set; }
    public int DisplayOrder { get; set; }
    public bool IsActive { get; set; } = true;
    public List<Season> Seasons { get; set; } = [];
}