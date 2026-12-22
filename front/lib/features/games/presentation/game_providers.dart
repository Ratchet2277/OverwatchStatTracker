import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/game_repository.dart';
import '../domain/game_models.dart';

typedef GameQuery = ({int seasonId, QueueType? queue, int page});

final gameRepositoryProvider = Provider<GameRepository>(
  (ref) => GameRepository(ref.watch(apiClientProvider)),
);

final gamesProvider = FutureProvider.family<PagedResultOfGameDto, GameQuery>(
  (ref, query) => ref.watch(gameRepositoryProvider).getGames(
        seasonId: query.seasonId,
        queue: query.queue,
        page: query.page,
      ),
);