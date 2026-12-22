import '../../../core/api/api_client.dart';
import '../domain/game_models.dart';

class GameRepository {
  GameRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedResult<GameDto>> getGames({
    required int seasonId,
    QueueType? queue,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      'games',
      queryParameters: {
        'seasonId': seasonId,
        if (queue != null) 'queue': _queueName(queue),
        'page': page,
        'pageSize': pageSize,
      },
    );
    return PagedResult<GameDto>.fromJson(
      response.data!,
      GameDto.fromJson,
    );
  }

  Future<GameDto> save(SaveGameRequest request, {int? id}) async {
    final response = id == null
        ? await _apiClient.dio.post<Map<String, dynamic>>('games', data: request.toJson())
        : await _apiClient.dio.put<Map<String, dynamic>>('games/$id', data: request.toJson());
    return GameDto.fromJson(response.data!);
  }

  Future<void> delete(int id) async {
    await _apiClient.dio.delete<void>('games/$id');
  }

  Future<List<String>> searchSquadMembers(String term) async {
    final response = await _apiClient.dio.get<List<dynamic>>(
      'squad-members',
      queryParameters: {'term': term},
    );
    return response.data!.cast<String>();
  }

  String _queueName(QueueType queue) => switch (queue) {
        QueueType.tank => 'Tank',
        QueueType.damage => 'Damage',
        QueueType.support => 'Support',
        QueueType.open => 'Open',
      };
}