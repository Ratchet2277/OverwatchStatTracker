import '../../../core/api/api_client.dart';
import '../domain/game_models.dart';

class GameRepository {
  GameRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<PagedResultOfGameDto> getGames({
    required int seasonId,
    QueueType? queue,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      'games',
      queryParameters: {
        'seasonId': seasonId,
        if (queue != null) 'queue': queue.value,
        'page': page,
        'pageSize': pageSize,
      },
    );
    return PagedResultOfGameDto.fromJson(response.data!);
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

}