import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:overwatch_tracker/core/api/api_client.dart';
import 'package:overwatch_tracker/core/config/app_config.dart';
import 'package:overwatch_tracker/core/storage/token_store.dart';
import 'package:overwatch_tracker/features/games/data/game_repository.dart';
import 'package:overwatch_tracker/features/games/domain/game_models.dart';
import 'package:overwatch_tracker/features/modes/data/catalog_repository.dart';

class _MockTokenStore extends Mock implements TokenStore {}

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this._responseFor);

  final ResponseBody Function(RequestOptions options) _responseFor;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return _responseFor(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _MockTokenStore tokenStore;
  late ApiClient apiClient;

  setUp(() {
    tokenStore = _MockTokenStore();
    when(() => tokenStore.readAccessToken()).thenAnswer((_) async => null);
    when(() => tokenStore.readRefreshToken()).thenAnswer((_) async => null);
    apiClient = ApiClient(
      config: const AppConfig(apiBaseUrl: 'https://tracker.test/api/'),
      tokenStore: tokenStore,
    );
  });

  tearDown(() => apiClient.close());

  test('catalog repository deserializes game modes and queue flags', () async {
    apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
      expect(options.uri.path, '/api/modes');
      return _jsonResponse([
        {
          'id': 1,
          'slug': '5v5-role-queue',
          'name': '5v5 Role Queue',
          'teamSize': 5,
          'rankSystem': 'Standard',
          'allowedQueues': 'Tank, Damage, Support, Open',
          'displayOrder': 1,
          'isActive': true,
        },
      ]);
    });

    final modes = await CatalogRepository(apiClient).getModes();

    expect(modes, hasLength(1));
    expect(modes.single.rankSystem, RankSystem.standard);
    expect(modes.single.allowedQueues, containsAll(QueueType.values));
  });

  test('game repository sends season and queue filters and parses the page', () async {
    apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
      expect(options.uri.path, '/api/games');
      expect(options.queryParameters['seasonId'], 12);
      expect(options.queryParameters['queue'], 'Damage');
      expect(options.queryParameters['page'], 2);
      return _jsonResponse({
        'items': [
          {
            'id': 7,
            'seasonId': 12,
            'queue': 'Damage',
            'map': {'id': 2, 'slug': 'kings-row', 'name': "King's Row", 'type': 'Hybrid', 'imageUrl': null},
            'heroes': [
              {'id': 4, 'slug': 'ana', 'name': 'Ana', 'role': 'Support', 'subRole': null, 'imageUrl': null},
            ],
            'squadMembers': [],
            'allyScore': 3,
            'enemyScore': 1,
            'isPlacement': false,
            'playedAt': '2026-12-22T01:00:00Z',
            'rank': {'tier': 2, 'division': 4, 'progress': 55, 'score': 1555},
          },
        ],
        'totalCount': 1,
        'page': 2,
        'pageSize': 20,
      });
    });

    final result = await GameRepository(apiClient).getGames(
      seasonId: 12,
      queue: QueueType.damage,
      page: 2,
    );

    expect(result.totalCount, 1);
    expect(result.items.single.map.name, "King's Row");
    expect(result.items.single.rank.score, 1555);
  });
}

ResponseBody _jsonResponse(Object body) => ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );