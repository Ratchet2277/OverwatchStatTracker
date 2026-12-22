using System.ComponentModel.DataAnnotations;
using DomainModel.Types;

namespace DomainModel;

public sealed record Rank(
    [property: Range(0, 7)] int Tier,
    [property: Range(1, 5)] int Division,
    [property: Range(0, 100)] int Progress)
{
    public int Score => Tier * 500 + (5 - Division) * 100 + Progress;

    public bool IsValidFor(RankSystem rankSystem) =>
        Tier >= 0 && Tier <= (rankSystem == RankSystem.Stadium ? 6 : 7) &&
        Division is >= 1 and <= 5 &&
        Progress is >= 0 and <= 100;
}