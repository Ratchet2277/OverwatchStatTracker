using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;
using DomainModel.Types;

namespace DomainModel;

public class Game
{
    public int Id { get; set; }
    public required string UserId { get; set; }
    public int SeasonId { get; set; }
    public QueueType Queue { get; set; }
    public int MapId { get; set; }
    public List<Hero> Heroes { get; set; } = [];
    public List<SquadMember> SquadMembers { get; set; } = [];

    [Range(0, int.MaxValue)]
    public int AllyScore { get; set; }

    [Range(0, int.MaxValue)]
    public int EnemyScore { get; set; }

    public bool IsPlacement { get; set; }
    public DateTimeOffset PlayedAt { get; set; }
    public Rank Rank { get; set; } = new(0, 5, 0);

    [JsonIgnore]
    public Map Map { get; set; } = null!;

    [JsonIgnore]
    public User User { get; set; } = null!;

    [JsonIgnore]
    public Season Season { get; set; } = null!;
}