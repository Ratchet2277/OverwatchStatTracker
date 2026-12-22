using DomainModel;
using DomainModel.Types;
using Xunit;

namespace Business.Tests;

public class RankTests
{
    [Theory]
    [InlineData(0, 5, 0, 0)]
    [InlineData(0, 1, 0, 400)]
    [InlineData(7, 1, 100, 4000)]
    public void Score_IsDerivedFromTierDivisionAndProgress(int tier, int division, int progress, int expected)
    {
        var rank = new Rank(tier, division, progress);

        Assert.Equal(expected, rank.Score);
    }

    [Theory]
    [InlineData(RankSystem.Standard, 0, 5, 0, true)]
    [InlineData(RankSystem.Standard, 7, 1, 100, true)]
    [InlineData(RankSystem.Standard, 8, 1, 0, false)]
    [InlineData(RankSystem.Stadium, 6, 1, 100, true)]
    [InlineData(RankSystem.Stadium, 7, 1, 0, false)]
    [InlineData(RankSystem.Standard, 0, 0, 0, false)]
    [InlineData(RankSystem.Standard, 0, 6, 0, false)]
    [InlineData(RankSystem.Standard, 0, 5, -1, false)]
    [InlineData(RankSystem.Standard, 0, 5, 101, false)]
    public void IsValidFor_EnforcesRankSystemBounds(
        RankSystem rankSystem,
        int tier,
        int division,
        int progress,
        bool expected)
    {
        var rank = new Rank(tier, division, progress);

        Assert.Equal(expected, rank.IsValidFor(rankSystem));
    }
}