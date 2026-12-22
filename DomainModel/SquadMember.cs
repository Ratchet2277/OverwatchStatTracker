using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;
using DomainModel.Types;

namespace DomainModel;

public class SquadMember
{
    [Required] public int Id { get; set; }

    [Required, StringLength(50)] public string Name { get; set; } = string.Empty;
    public Role Role { get; set; }

    [Required] public User MainUser { get; set; } = null!;

    [JsonIgnore] public List<Game> Games { get; set; } = [];
}