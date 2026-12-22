import '../../../core/api/api_client.dart';
import '../../games/domain/game_models.dart';
import '../domain/stats_models.dart';

class StatsRepository {
  StatsRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<SeriesDto> winRateByHero(int seasonId, {QueueType? queue}) =>
      _getSeries('winrate/by-hero', seasonId, queue: queue);

  Future<SeriesDto> winRateByQueue(int seasonId, {QueueType? queue}) =>
      _getSeries('winrate/by-queue', seasonId, queue: queue);

  Future<SeriesDto> winRateByWeekday(int seasonId, {QueueType? queue}) =>
      _getSeries('winrate/by-weekday', seasonId, queue: queue);

  Future<SeriesDto> winRateByHour(int seasonId, {QueueType? queue}) =>
      _getSeries('winrate/by-hour', seasonId, queue: queue);

  Future<SeriesDto> rankEvolution(int seasonId, {QueueType? queue}) =>
      _getSeries('rank-evolution', seasonId, queue: queue);

  Future<AverageProgressDto> averageProgress(int seasonId, {QueueType? queue}) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      'stats/average-progress',
      queryParameters: {
        'seasonId': seasonId,
        if (queue != null) 'queue': _queueName(queue),
      },
    );
    return AverageProgressDto.fromJson(response.data!);
  }

  Future<SeriesDto> _getSeries(String route, int seasonId, {QueueType? queue}) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      'stats/$route',
      queryParameters: {
        'seasonId': seasonId,
        if (queue != null) 'queue': _queueName(queue),
      },
    );
    return SeriesDto.fromJson(response.data!);
  }

  String _queueName(QueueType queue) => switch (queue) {
        QueueType.tank => 'Tank',
        QueueType.damage => 'Damage',
        QueueType.support => 'Support',
        QueueType.open => 'Open',
      };
}