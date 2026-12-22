import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../games/domain/game_models.dart';
import '../data/stats_repository.dart';
import '../domain/stats_models.dart';

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => StatsRepository(ref.watch(apiClientProvider)),
);

typedef StatsQuery = ({int seasonId, QueueType? queue});

final heroWinRateProvider = FutureProvider.family<SeriesDto, StatsQuery>(
  (ref, query) => ref.watch(statsRepositoryProvider).winRateByHero(query.seasonId, queue: query.queue),
);

final queueWinRateProvider = FutureProvider.family<SeriesDto, StatsQuery>(
  (ref, query) => ref.watch(statsRepositoryProvider).winRateByQueue(query.seasonId, queue: query.queue),
);

final rankEvolutionProvider = FutureProvider.family<SeriesDto, StatsQuery>(
  (ref, query) => ref.watch(statsRepositoryProvider).rankEvolution(query.seasonId, queue: query.queue),
);

final averageProgressProvider = FutureProvider.family<AverageProgressDto, StatsQuery>(
  (ref, query) => ref.watch(statsRepositoryProvider).averageProgress(query.seasonId, queue: query.queue),
);