import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/domain/game_models.dart';
import '../data/admin_repository.dart';
import 'admin_providers.dart';

class SeasonGroupAdminTab extends ConsumerWidget {
  const SeasonGroupAdminTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(adminSeasonGroupsProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _SeasonGroupMessage(
          message: error.toString(),
          action: TextButton(onPressed: () => ref.invalidate(adminSeasonGroupsProvider), child: const Text('Retry')),
        ),
        data: (groups) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  Expanded(child: Text('${groups.length} season groups', style: Theme.of(context).textTheme.titleMedium)),
                  FilledButton.icon(
                    onPressed: () => _createGroup(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('New season group'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: groups.isEmpty
                  ? const Center(child: Text('No season groups found.'))
                  : ListView.builder(
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        return ExpansionTile(
                          title: Text(group.name),
                          subtitle: Text('Season ${group.number} · ${group.startDate.toLocal().toString().split(' ').first}'),
                          children: [
                            for (final season in group.seasons)
                              ListTile(
                                title: Text(season.gameModeName),
                                subtitle: Text('${season.gameModeSlug} · ${season.seasonGroupName}'),
                                trailing: OutlinedButton.icon(
                                  onPressed: () => _editPools(context, ref, season.id),
                                  icon: const Icon(Icons.tune),
                                  label: const Text('Edit pools'),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      );

  Future<void> _createGroup(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(adminRepositoryProvider);
    try {
      final results = await Future.wait([
        repository.getSeasonGroupDraft(),
        repository.getHeroes(),
        repository.getMaps(),
      ]);
      if (!context.mounted) return;
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => SeasonGroupWizardDialog(
          drafts: results[0] as List<AdminSeasonDraft>,
          heroes: results[1] as List<HeroDto>,
          maps: results[2] as List<MapDto>,
        ),
      );
      if (saved == true) ref.invalidate(adminSeasonGroupsProvider);
    } on DioException catch (error) {
      if (context.mounted) _showAdminError(context, error);
    }
  }

  Future<void> _editPools(BuildContext context, WidgetRef ref, int seasonId) async {
    final repository = ref.read(adminRepositoryProvider);
    try {
      final results = await Future.wait([
        repository.getSeason(seasonId),
        repository.getHeroes(),
        repository.getMaps(),
      ]);
      if (!context.mounted) return;
      final season = results[0] as SeasonDto?;
      if (season == null) return;
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => SeasonPoolsDialog(
          season: season,
          heroes: results[1] as List<HeroDto>,
          maps: results[2] as List<MapDto>,
        ),
      );
      if (saved == true) {
        ref.invalidate(adminSeasonGroupsProvider);
      }
    } on DioException catch (error) {
      if (context.mounted) _showAdminError(context, error);
    }
  }
}

class SeasonGroupWizardDialog extends ConsumerStatefulWidget {
  const SeasonGroupWizardDialog({required this.drafts, required this.heroes, required this.maps, super.key});

  final List<AdminSeasonDraft> drafts;
  final List<HeroDto> heroes;
  final List<MapDto> maps;

  @override
  ConsumerState<SeasonGroupWizardDialog> createState() => _SeasonGroupWizardDialogState();
}

class _SeasonGroupWizardDialogState extends ConsumerState<SeasonGroupWizardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  late List<AdminSeasonDraft> _drafts = widget.drafts;
  DateTime _startDate = DateTime.now();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Create season group'),
        content: SizedBox(
          width: 820,
          height: 620,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Group name'),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Enter a name.' : null,
                  ),
                  TextFormField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Season number'),
                    validator: (value) => int.tryParse(value ?? '') == null ? 'Enter a season number.' : null,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _chooseDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text('Starts ${_startDate.toLocal().toString().split(' ').first}'),
                    ),
                  ),
                  const Divider(),
                  if (_drafts.isEmpty)
                    const Expanded(child: Center(child: Text('No active game modes are available.')))
                  else
                    Expanded(
                      child: DefaultTabController(
                        length: _drafts.length,
                        child: Column(
                          children: [
                            TabBar(
                              isScrollable: true,
                              tabs: [
                                for (final draft in _drafts)
                                  Tab(text: '${draft.include ? '✓ ' : ''}${draft.modeName}'),
                              ],
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  for (var index = 0; index < _drafts.length; index++) _modeDraftContent(index),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                ],
              ),
            ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Create group')),
        ],
      );

  Widget _modeDraftContent(int index) {
    final draft = _drafts[index];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Include ${draft.modeName}'),
            value: draft.include,
            onChanged: (include) => _replaceDraft(index, include: include),
          ),
          _poolHeader(
            'Heroes',
            draft.heroIds.length,
            widget.heroes.length,
            () => _replaceDraft(index, heroIds: widget.heroes.map((hero) => hero.id).toList()),
            () => _replaceDraft(index, heroIds: []),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: widget.heroes.map((hero) => FilterChip(
                  label: Text(hero.name),
                  selected: draft.heroIds.contains(hero.id),
                  onSelected: (selected) => _toggleHero(index, hero.id, selected),
                )).toList(),
          ),
          const SizedBox(height: 12),
          _poolHeader(
            'Maps',
            draft.mapIds.length,
            widget.maps.length,
            () => _replaceDraft(index, mapIds: widget.maps.map((map) => map.id).toList()),
            () => _replaceDraft(index, mapIds: []),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: widget.maps.map((map) => FilterChip(
                  label: Text(map.name),
                  selected: draft.mapIds.contains(map.id),
                  onSelected: (selected) => _toggleMap(index, map.id, selected),
                )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _poolHeader(String title, int selected, int total, VoidCallback selectAll, VoidCallback clear) => Row(
        children: [
          Expanded(child: Text('$title ($selected/$total)', style: Theme.of(context).textTheme.titleSmall)),
          TextButton(onPressed: selectAll, child: const Text('Select all')),
          TextButton(onPressed: clear, child: const Text('Clear')),
        ],
      );

  void _replaceDraft(int index, {bool? include, List<int>? heroIds, List<int>? mapIds}) {
    final current = _drafts[index];
    final updated = AdminSeasonDraft(
      modeId: current.modeId,
      modeSlug: current.modeSlug,
      modeName: current.modeName,
      include: include ?? current.include,
      heroIds: heroIds ?? current.heroIds,
      mapIds: mapIds ?? current.mapIds,
    );
    setState(() {
      _drafts = [..._drafts]..[index] = updated;
    });
  }

  void _toggleHero(int index, int heroId, bool selected) {
    final ids = _drafts[index].heroIds.toSet();
    selected ? ids.add(heroId) : ids.remove(heroId);
    _replaceDraft(index, heroIds: ids.toList());
  }

  void _toggleMap(int index, int mapId, bool selected) {
    final ids = _drafts[index].mapIds.toSet();
    selected ? ids.add(mapId) : ids.remove(mapId);
    _replaceDraft(index, mapIds: ids.toList());
  }

  Future<void> _chooseDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (value != null && mounted) setState(() => _startDate = value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_drafts.any((draft) => draft.include)) {
      setState(() => _error = 'Include at least one game mode.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).createSeasonGroup(
            name: _nameController.text.trim(),
            number: int.parse(_numberController.text),
            startDate: _startDate,
            seasons: _drafts,
          );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (error) {
      setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class SeasonPoolsDialog extends ConsumerStatefulWidget {
  const SeasonPoolsDialog({required this.season, required this.heroes, required this.maps, super.key});

  final SeasonDto season;
  final List<HeroDto> heroes;
  final List<MapDto> maps;

  @override
  ConsumerState<SeasonPoolsDialog> createState() => _SeasonPoolsDialogState();
}

class _SeasonPoolsDialogState extends ConsumerState<SeasonPoolsDialog> {
  late final Set<int> _heroIds = widget.season.heroPool.map((hero) => hero.id).toSet();
  late final Set<int> _mapIds = widget.season.mapPool.map((map) => map.id).toSet();
  bool _saving = false;
  String? _error;

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('Edit pools · ${widget.season.gameModeName}'),
        content: SizedBox(
          width: 820,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Heroes (${_heroIds.length}/${widget.heroes.length})'),
                Wrap(
                  spacing: 6,
                  children: widget.heroes.map((hero) => FilterChip(
                        label: Text(hero.name),
                        selected: _heroIds.contains(hero.id),
                        onSelected: (selected) => setState(() {
                          selected ? _heroIds.add(hero.id) : _heroIds.remove(hero.id);
                        }),
                      )).toList(),
                ),
                const SizedBox(height: 16),
                Text('Maps (${_mapIds.length}/${widget.maps.length})'),
                Wrap(
                  spacing: 6,
                  children: widget.maps.map((map) => FilterChip(
                        label: Text(map.name),
                        selected: _mapIds.contains(map.id),
                        onSelected: (selected) => setState(() {
                          selected ? _mapIds.add(map.id) : _mapIds.remove(map.id);
                        }),
                      )).toList(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save pools')),
        ],
      );

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).updateSeasonPools(
            widget.season.id,
            _heroIds.toList(),
            _mapIds.toList(),
          );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (error) {
      setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _SeasonGroupMessage extends StatelessWidget {
  const _SeasonGroupMessage({required this.message, this.action});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [Text(message), ?action],
        ),
      );
}

String _errorText(DioException error) {
  final data = error.response?.data;
  if (data is Map && data['detail'] is String) return data['detail'] as String;
  return error.message ?? 'The request could not be completed.';
}

void _showAdminError(BuildContext context, DioException error) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_errorText(error))));
}