using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Identity;

namespace DomainModel;

public class User : IdentityUser
{
    public string? DisplayName { get; set; }

    [StringLength(50)] public string FirstName { get; set; } = string.Empty;
    [StringLength(50)] public string LastName { get; set; } = string.Empty;

    [JsonIgnore] public List<Game> Games { get; set; } = [];
}