import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers.dart';
import '../../games/domain/game_models.dart';
import '../data/catalog_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(apiClientProvider)),
);

final gameModesProvider = FutureProvider<List<GameModeDto>>(
  (ref) => ref.watch(catalogRepositoryProvider).getModes(),
);

final modeSeasonsProvider = FutureProvider.family<List<SeasonSummaryDto>, int>(
  (ref, modeId) => ref.watch(catalogRepositoryProvider).getSeasons(modeId),
);

class SelectedModeController extends Notifier<String?> {
  static const _preferenceKey = 'selected_game_mode';

  @override
  String? build() => null;

  Future<void> restore() async {
    final preferences = await SharedPreferences.getInstance();
    state = preferences.getString(_preferenceKey);
  }

  Future<void> select(String slug) async {
    state = slug;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, slug);
  }
}

final selectedModeProvider = NotifierProvider<SelectedModeController, String?>(SelectedModeController.new);

class SelectedSeasonController extends Notifier<int?> {
  String? _currentModeSlug;

  @override
  int? build() => null;

  Future<int?> restoreForMode(String modeSlug) async {
    if (_currentModeSlug == modeSlug) {
      return state;
    }

    _currentModeSlug = modeSlug;
    final preferences = await SharedPreferences.getInstance();
    state = preferences.getInt(_preferenceKey(modeSlug));
    return state;
  }

  Future<void> select(String modeSlug, int? seasonId) async {
    _currentModeSlug = modeSlug;
    state = seasonId;
    final preferences = await SharedPreferences.getInstance();
    final key = _preferenceKey(modeSlug);
    if (seasonId == null) {
      await preferences.remove(key);
    } else {
      await preferences.setInt(key, seasonId);
    }
  }

  String _preferenceKey(String modeSlug) => 'selected_season_$modeSlug';
}

final selectedSeasonProvider = NotifierProvider<SelectedSeasonController, int?>(SelectedSeasonController.new);

final selectedGameModeProvider = FutureProvider<GameModeDto?>((ref) async {
  final modes = await ref.watch(gameModesProvider.future);
  if (modes.isEmpty) {
    return null;
  }

  final selectedSlug = ref.watch(selectedModeProvider);
  for (final mode in modes) {
    if (mode.slug == selectedSlug) {
      return mode;
    }
  }

  final firstMode = modes.first;
  await ref.read(selectedModeProvider.notifier).select(firstMode.slug);
  return firstMode;
});

final selectedSeasonDataProvider = FutureProvider<SeasonDto?>((ref) async {
  final mode = await ref.watch(selectedGameModeProvider.future);
  if (mode == null) {
    return null;
  }

  final seasons = await ref.watch(modeSeasonsProvider(mode.id).future);
  if (seasons.isEmpty) {
    await ref.read(selectedSeasonProvider.notifier).select(mode.slug, null);
    return null;
  }

  var selectedId = await ref.read(selectedSeasonProvider.notifier).restoreForMode(mode.slug);
  if (selectedId == null || seasons.every((season) => season.id != selectedId)) {
    final current = await ref.read(catalogRepositoryProvider).getCurrentSeason(mode.id);
    final currentId = current?.id ?? seasons.first.id;
    await ref.read(selectedSeasonProvider.notifier).select(mode.slug, currentId);
    return current ?? ref.read(catalogRepositoryProvider).getSeason(currentId);
  }

  return ref.read(catalogRepositoryProvider).getSeason(selectedId);
});