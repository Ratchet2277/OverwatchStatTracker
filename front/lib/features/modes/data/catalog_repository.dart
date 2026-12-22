import 'package:dio/dio.dart';

import '../../../api/generated/api_models.dart';
import '../../../core/api/api_client.dart';

class CatalogRepository {
  CatalogRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<GameModeDto>> getModes() async {
    final response = await _apiClient.dio.get<List<dynamic>>('modes');
    return response.data!
        .map((item) => GameModeDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<SeasonSummaryDto>> getSeasons(int modeId) async {
    final response = await _apiClient.dio.get<List<dynamic>>('modes/$modeId/seasons');
    return response.data!
        .map((item) => SeasonSummaryDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SeasonDto?> getCurrentSeason(int modeId) async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>('modes/$modeId/seasons/current');
      return SeasonDto.fromJson(response.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  Future<SeasonDto?> getSeason(int seasonId) async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>('seasons/$seasonId');
      return SeasonDto.fromJson(response.data!);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }
}