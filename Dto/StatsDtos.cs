namespace Dto;

public sealed record SeriesDto(
    IReadOnlyList<string> Labels,
    IReadOnlyList<SeriesItemDto> Series);

public sealed record SeriesItemDto(
    string Name,
    IReadOnlyList<double> Values);

public sealed record AverageProgressDto(
    double? AverageWin,
    double? AverageLoss);