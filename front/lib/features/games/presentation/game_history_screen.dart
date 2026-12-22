import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../modes/presentation/mode_providers.dart';
import '../domain/game_models.dart';
import 'game_providers.dart';

class GameHistoryScreen extends ConsumerStatefulWidget {
  const GameHistoryScreen({super.key});

  @override
  ConsumerState<GameHistoryScreen> createState() => _GameHistoryScreenState();
}

class _GameHistoryScreenState extends ConsumerState<GameHistoryScreen> {
  QueueType? _queue;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(selectedGameModeProvider);
    final season = ref.watch(selectedSeasonDataProvider);
    if (mode.isLoading || season.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (mode.hasError || season.hasError) {
      return const Center(child: Text('Game history could not be loaded.'));
    }
    if (mode.value == null || season.value == null) {
      return const Center(child: Text('No season is available for this game mode yet.'));
    }

    final selectedMode = mode.value!;
    final selectedSeason = season.value!;
    final int seasonId = selectedSeason.id;
    final queue = selectedMode.allowedQueues.contains(_queue) ? _queue : null;
    final GameQuery query = (seasonId: seasonId, queue: queue, page: _page);
    final games = ref.watch(gamesProvider(query));

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Expanded(child: Text('Game history', style: Theme.of(context).textTheme.headlineSmall)),
                DropdownButton<String>(
                  value: queue == null ? 'all' : queue.name,
                  onChanged: (value) {
                    setState(() {
                      _queue = value == null || value == 'all' ? null : QueueType.values.byName(value);
                      _page = 1;
                    });
                  },
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('All queues')),
                    for (final queue in selectedMode.allowedQueues)
                      DropdownMenuItem(value: queue.name, child: Text(_queueLabel(queue))),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: games.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: TextButton.icon(
                  onPressed: () => ref.invalidate(gamesProvider(query)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Could not load games. Retry'),
                ),
              ),
              data: (result) => RefreshIndicator(
                onRefresh: () async => ref.invalidate(gamesProvider(query)),
                child: result.items.isEmpty
                    ? ListView(children: const [SizedBox(height: 180), Center(child: Text('No games recorded yet.'))])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: result.items.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) => _GameCard(game: result.items[index]),
                      ),
              ),
            ),
          ),
          games.whenOrNull(
                data: (result) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _page > 1 ? () => setState(() => _page--) : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text('Page $_page · ${result.totalCount} games'),
                      IconButton(
                        onPressed: _page * 20 < result.totalCount ? () => setState(() => _page++) : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/games/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add game'),
      ),
    );
  }

  String _queueLabel(QueueType queue) => switch (queue) {
        QueueType.tank => 'Tank',
        QueueType.damage => 'Damage',
        QueueType.support => 'Support',
        QueueType.open => 'Open',
        QueueType.unknownDefaultOpenApi => 'Unknown',
      };
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.game});

  final GameDto game;

  @override
  Widget build(BuildContext context) {
    final didWin = game.allyScore > game.enemyScore;
    final isDraw = game.allyScore == game.enemyScore;
    final color = didWin ? Colors.green : isDraw ? Colors.amber : Colors.red;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(didWin ? Icons.check : isDraw ? Icons.remove : Icons.close, color: color),
        ),
        title: Text('${game.map.name} · ${_queueLabel(game.queue)}'),
        subtitle: Text(
          '${game.playedAt.toLocal()}\n${game.heroes.map((hero) => hero.name).join(', ')}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${game.allyScore} – ${game.enemyScore}', style: Theme.of(context).textTheme.titleMedium),
            Text('Rank ${game.rank.score}'),
          ],
        ),
      ),
    );
  }

  static String _queueLabel(QueueType queue) => switch (queue) {
        QueueType.tank => 'Tank',
        QueueType.damage => 'Damage',
        QueueType.support => 'Support',
        QueueType.open => 'Open',
        QueueType.unknownDefaultOpenApi => 'Unknown',
      };
}