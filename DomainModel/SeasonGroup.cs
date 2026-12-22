namespace DomainModel;

public class SeasonGroup
{
    public int Id { get; set; }
    public required string Name { get; set; }
    public int Number { get; set; }
    public DateOnly StartDate { get; set; }
    public DateOnly? EndDate { get; set; }
    public List<Season> Seasons { get; set; } = [];
}