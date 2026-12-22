import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(apiClientProvider)),
);

final adminHeroesProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).getHeroes(),
);

final adminMapsProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).getMaps(),
);

final adminModesProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).getModes(),
);

final adminSeasonGroupsProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).getSeasonGroups(),
);

final adminSeasonDraftProvider = FutureProvider(
  (ref) => ref.watch(adminRepositoryProvider).getSeasonGroupDraft(),
);

final adminTestGamesAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(adminRepositoryProvider).canGenerateTestGames(),
);
