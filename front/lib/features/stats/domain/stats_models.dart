class SeriesDto {
  const SeriesDto({required this.labels, required this.series});

  final List<String> labels;
  final List<SeriesItemDto> series;

  factory SeriesDto.fromJson(Map<String, dynamic> json) => SeriesDto(
        labels: (json['labels'] as List<dynamic>).cast<String>(),
        series: (json['series'] as List<dynamic>)
            .map((item) => SeriesItemDto.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class SeriesItemDto {
  const SeriesItemDto({required this.name, required this.values});

  final String name;
  final List<double> values;

  factory SeriesItemDto.fromJson(Map<String, dynamic> json) => SeriesItemDto(
        name: json['name'] as String,
        values: (json['values'] as List<dynamic>).map((value) => (value as num).toDouble()).toList(),
      );
}

class AverageProgressDto {
  const AverageProgressDto({required this.averageWin, required this.averageLoss});

  final double? averageWin;
  final double? averageLoss;

  factory AverageProgressDto.fromJson(Map<String, dynamic> json) => AverageProgressDto(
        averageWin: (json['averageWin'] as num?)?.toDouble(),
        averageLoss: (json['averageLoss'] as num?)?.toDouble(),
      );
}