import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../modes/presentation/mode_providers.dart';
import '../../stats/presentation/stats_providers.dart';
import '../domain/game_models.dart';
import 'game_providers.dart';

class GameFormScreen extends ConsumerStatefulWidget {
  const GameFormScreen({super.key});

  @override
  ConsumerState<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends ConsumerState<GameFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _allyScoreController = TextEditingController(text: '0');
  final _enemyScoreController = TextEditingController(text: '0');
  final _squadMembersController = TextEditingController();
  final Set<int> _selectedHeroIds = {};
  QueueType? _queue;
  int? _mapId;
  int _tier = 0;
  int _division = 5;
  int _progress = 0;
  DateTime _playedAt = DateTime.now();
  bool _isPlacement = false;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _allyScoreController.dispose();
    _enemyScoreController.dispose();
    _squadMembersController.dispose();
    super.dispose();
  }

  Future<void> _selectPlayedAt() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _playedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_playedAt));
    if (time == null || !mounted) {
      return;
    }

    setState(() {
      _playedAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save(SeasonDto season, QueueType queue, int mapId, int tier) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final heroIds = _selectedHeroIds.where((id) => season.heroPool.any((hero) => hero.id == id)).toList();
    if (heroIds.isEmpty) {
      setState(() => _error = 'Choose at least one hero.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final request = SaveGameRequest(
        seasonId: season.id,
        queue: queue,
        mapId: mapId,
        heroIds: heroIds,
        squadMembers: _squadMembersController.text
            .split(',')
            .map((name) => name.trim())
            .where((name) => name.isNotEmpty)
            .toList(),
        allyScore: int.parse(_allyScoreController.text),
        enemyScore: int.parse(_enemyScoreController.text),
        isPlacement: _isPlacement,
        playedAt: _playedAt,
        rank: RankInput(tier: tier, division: _division, progress: _progress),
      );

      await ref.read(gameRepositoryProvider).save(request);
      ref.invalidate(gamesProvider);
      ref.invalidate(rankEvolutionProvider((seasonId: season.id, queue: null)));
      ref.invalidate(averageProgressProvider((seasonId: season.id, queue: null)));
      if (mounted) {
        context.go('/games');
      }
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(selectedGameModeProvider);
    final season = ref.watch(selectedSeasonDataProvider);
    if (mode.isLoading || season.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (mode.hasError || season.hasError) {
      return const Center(child: Text('The game form could not be loaded.'));
    }
    if (mode.value == null || season.value == null) {
      return const Center(child: Text('Select a game mode with an available season.'));
    }

    final selectedMode = mode.value!;
    final selectedSeason = season.value!;
    if (selectedMode.rankSystem == RankSystem.unknownDefaultOpenApi) {
      return const Center(child: Text('This game mode uses an unsupported rank system.'));
    }
    if (selectedSeason.mapPool.isEmpty || selectedSeason.heroPool.isEmpty || selectedMode.allowedQueues.isEmpty) {
      return const Center(child: Text('This season has no maps, heroes, or queues available.'));
    }

    final queue = selectedMode.allowedQueues.contains(_queue) ? _queue! : selectedMode.allowedQueues.first;
    final mapId = selectedSeason.mapPool.any((map) => map.id == _mapId) ? _mapId! : selectedSeason.mapPool.first.id;
    final maxTier = selectedMode.rankSystem == RankSystem.standard ? 7 : 6;
    final tier = _tier.clamp(0, maxTier);
    final tierNames = _tierNames(selectedMode.rankSystem, maxTier);

    return Scaffold(
      appBar: AppBar(title: const Text('Add a game')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<QueueType>(
              initialValue: queue,
              decoration: const InputDecoration(labelText: 'Queue', border: OutlineInputBorder()),
              items: selectedMode.allowedQueues
                  .map((item) => DropdownMenuItem(value: item, child: Text(_queueLabel(item))))
                  .toList(),
              onChanged: (value) => setState(() => _queue = value),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: mapId,
              decoration: const InputDecoration(labelText: 'Map', border: OutlineInputBorder()),
              items: selectedSeason.mapPool
                  .map((map) => DropdownMenuItem(value: map.id, child: Text(map.name)))
                  .toList(),
              onChanged: (value) => setState(() => _mapId = value),
            ),
            const SizedBox(height: 20),
            Text('Heroes', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: selectedSeason.heroPool.map((hero) {
                final selected = _selectedHeroIds.contains(hero.id);
                return FilterChip(
                  label: Text(hero.name),
                  selected: selected,
                  onSelected: (value) => setState(() {
                    value ? _selectedHeroIds.add(hero.id) : _selectedHeroIds.remove(hero.id);
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _scoreField('Your score', _allyScoreController)),
                const SizedBox(width: 12),
                Expanded(child: _scoreField('Enemy score', _enemyScoreController)),
              ],
            ),
            const SizedBox(height: 16),
            Text('Rank: ${tierNames[tier]} $_division · $_progress%'),
            DropdownButtonFormField<int>(
              initialValue: tier,
              decoration: const InputDecoration(labelText: 'Tier', border: OutlineInputBorder()),
              items: [
                for (var index = 0; index <= maxTier; index++)
                  DropdownMenuItem(value: index, child: Text(tierNames[index])),
              ],
              onChanged: (value) => setState(() => _tier = value ?? 0),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _division,
              decoration: const InputDecoration(labelText: 'Division', border: OutlineInputBorder()),
              items: [for (var division = 5; division >= 1; division--) DropdownMenuItem(value: division, child: Text('$division'))],
              onChanged: (value) => setState(() => _division = value ?? 5),
            ),
            const SizedBox(height: 12),
            Text('Progress: $_progress%'),
            Slider(value: _progress.toDouble(), min: 0, max: 100, divisions: 100, onChanged: (value) => setState(() => _progress = value.round())),
            TextFormField(
              controller: _squadMembersController,
              decoration: const InputDecoration(
                labelText: 'Squad members',
                hintText: 'Comma-separated names',
                border: OutlineInputBorder(),
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Placement game'),
              value: _isPlacement,
              onChanged: (value) => setState(() => _isPlacement = value ?? false),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _selectPlayedAt,
                icon: const Icon(Icons.calendar_today),
                label: Text('Played at ${_playedAt.toLocal()}'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : () => _save(selectedSeason, queue, mapId, tier),
              icon: const Icon(Icons.save),
              label: Text(_isSaving ? 'Saving…' : 'Save game'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreField(String label, TextEditingController controller) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (value) => int.tryParse(value ?? '') == null ? 'Enter a score.' : null,
      );

  List<String> _tierNames(RankSystem rankSystem, int maxTier) {
    if (rankSystem == RankSystem.standard) {
      return const ['Bronze', 'Silver', 'Gold', 'Platinum', 'Diamond', 'Master', 'Grandmaster', 'Champion'];
    }

    return [
      for (var index = 0; index <= maxTier; index++)
        if (index == 0) 'Rookie' else if (index == maxTier) 'Legend' else 'Tier ${index + 1}',
    ];
  }

  String _queueLabel(QueueType queue) => switch (queue) {
        QueueType.tank => 'Tank',
        QueueType.damage => 'Damage',
        QueueType.support => 'Support',
        QueueType.open => 'Open',
        QueueType.unknownDefaultOpenApi => 'Unknown',
      };
}