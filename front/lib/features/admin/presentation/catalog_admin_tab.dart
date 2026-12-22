import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/domain/game_models.dart';
import 'admin_providers.dart';

class HeroCatalogTab extends ConsumerWidget {
  const HeroCatalogTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(adminHeroesProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(message: error.toString(), onRetry: () => ref.invalidate(adminHeroesProvider)),
        data: (heroes) => Column(
          children: [
            _ListHeader(title: '${heroes.length} heroes', onAdd: () => _editHero(context, ref)),
            Expanded(
              child: ListView.builder(
                itemCount: heroes.length,
                itemBuilder: (context, index) {
                  final hero = heroes[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text(hero.name.isEmpty ? '?' : hero.name.substring(0, 1))),
                    title: Text(hero.name),
                    subtitle: Text('${hero.role.name} · ${hero.slug}'),
                    trailing: Wrap(
                      children: [
                        IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editHero(context, ref, hero)),
                        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteHero(context, ref, hero)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  Future<void> _editHero(BuildContext context, WidgetRef ref, [HeroDto? hero]) async {
    try {
      final seasons = await ref.read(adminRepositoryProvider).getCurrentSeasons();
      if (!context.mounted) return;
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => HeroEditorDialog(hero: hero, currentSeasons: seasons),
      );
      if (saved == true) ref.invalidate(adminHeroesProvider);
    } on DioException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _deleteHero(BuildContext context, WidgetRef ref, HeroDto hero) async {
    if (!await _confirmDelete(context, hero.name)) return;
    try {
      await ref.read(adminRepositoryProvider).deleteHero(hero.id);
      ref.invalidate(adminHeroesProvider);
    } on DioException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }
}

class MapCatalogTab extends ConsumerWidget {
  const MapCatalogTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(adminMapsProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(message: error.toString(), onRetry: () => ref.invalidate(adminMapsProvider)),
        data: (maps) => Column(
          children: [
            _ListHeader(title: '${maps.length} maps', onAdd: () => _editMap(context, ref)),
            Expanded(
              child: ListView.builder(
                itemCount: maps.length,
                itemBuilder: (context, index) {
                  final map = maps[index];
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.map_outlined)),
                    title: Text(map.name),
                    subtitle: Text('${map.type.name} · ${map.slug}'),
                    trailing: Wrap(
                      children: [
                        IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editMap(context, ref, map)),
                        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteMap(context, ref, map)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  Future<void> _editMap(BuildContext context, WidgetRef ref, [MapDto? map]) async {
    try {
      final seasons = await ref.read(adminRepositoryProvider).getCurrentSeasons();
      if (!context.mounted) return;
      final saved = await showDialog<bool>(
        context: context,
        builder: (_) => MapEditorDialog(map: map, currentSeasons: seasons),
      );
      if (saved == true) ref.invalidate(adminMapsProvider);
    } on DioException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _deleteMap(BuildContext context, WidgetRef ref, MapDto map) async {
    if (!await _confirmDelete(context, map.name)) return;
    try {
      await ref.read(adminRepositoryProvider).deleteMap(map.id);
      ref.invalidate(adminMapsProvider);
    } on DioException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }
}

class GameModeCatalogTab extends ConsumerWidget {
  const GameModeCatalogTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(adminModesProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _LoadError(message: error.toString(), onRetry: () => ref.invalidate(adminModesProvider)),
        data: (modes) => Column(
          children: [
            _ListHeader(title: '${modes.length} game modes', onAdd: () => _editMode(context, ref)),
            Expanded(
              child: ListView.builder(
                itemCount: modes.length,
                itemBuilder: (context, index) {
                  final mode = modes[index];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${mode.teamSize}')),
                    title: Text(mode.name),
                    subtitle: Text('${mode.rankSystem.name} · ${mode.allowedQueues.map(_queueLabel).join(', ')}'),
                    trailing: Wrap(
                      children: [
                        IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editMode(context, ref, mode)),
                        IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _deleteMode(context, ref, mode)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

  Future<void> _editMode(BuildContext context, WidgetRef ref, [GameModeDto? mode]) async {
    final saved = await showDialog<bool>(context: context, builder: (_) => GameModeEditorDialog(mode: mode));
    if (saved == true) ref.invalidate(adminModesProvider);
  }

  Future<void> _deleteMode(BuildContext context, WidgetRef ref, GameModeDto mode) async {
    if (!await _confirmDelete(context, mode.name)) return;
    try {
      await ref.read(adminRepositoryProvider).deleteMode(mode.id);
      ref.invalidate(adminModesProvider);
    } on DioException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }
}

class HeroEditorDialog extends ConsumerStatefulWidget {
  const HeroEditorDialog({required this.currentSeasons, this.hero, super.key});

  final HeroDto? hero;
  final List<SeasonDto> currentSeasons;

  @override
  ConsumerState<HeroEditorDialog> createState() => _HeroEditorDialogState();
}

class _HeroEditorDialogState extends ConsumerState<HeroEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _slug = TextEditingController(text: widget.hero?.slug ?? '');
  late final _name = TextEditingController(text: widget.hero?.name ?? '');
  late final _subRole = TextEditingController(text: widget.hero?.subRole ?? '');
  late final _imageUrl = TextEditingController(text: widget.hero?.imageUrl ?? '');
  late Role _role = widget.hero?.role ?? Role.damage;
  late final Set<int> _selectedSeasons = widget.hero == null ? widget.currentSeasons.map((season) => season.id).toSet() : {};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _slug.dispose();
    _name.dispose();
    _subRole.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.hero == null ? 'Add hero' : 'Edit hero'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _requiredField(_slug, 'Slug'),
                  _requiredField(_name, 'Name'),
                  DropdownButtonFormField<Role>(
                    initialValue: _role,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: Role.values
                        .where((role) => role != Role.unknownDefaultOpenApi)
                        .map((role) => DropdownMenuItem(value: role, child: Text(_roleLabel(role))))
                        .toList(),
                    onChanged: (role) => setState(() => _role = role ?? Role.damage),
                  ),
                  TextField(controller: _subRole, decoration: const InputDecoration(labelText: 'Sub-role')),
                  TextField(controller: _imageUrl, decoration: const InputDecoration(labelText: 'Image URL or asset path')),
                  _SeasonAttachmentPicker(
                    seasons: widget.currentSeasons,
                    selectedIds: _selectedSeasons,
                    onChanged: (id, selected) => setState(() {
                      selected ? _selectedSeasons.add(id) : _selectedSeasons.remove(id);
                    }),
                  ),
                  if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save')),
        ],
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).saveHero(
            id: widget.hero?.id,
            slug: _slug.text,
            name: _name.text,
            role: _role,
            subRole: _subRole.text.trim().isEmpty ? null : _subRole.text.trim(),
            imageUrl: _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
            attachToSeasonIds: _selectedSeasons.toList(),
          );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (error) {
      setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class MapEditorDialog extends ConsumerStatefulWidget {
  const MapEditorDialog({required this.currentSeasons, this.map, super.key});

  final MapDto? map;
  final List<SeasonDto> currentSeasons;

  @override
  ConsumerState<MapEditorDialog> createState() => _MapEditorDialogState();
}

class _MapEditorDialogState extends ConsumerState<MapEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _slug = TextEditingController(text: widget.map?.slug ?? '');
  late final _name = TextEditingController(text: widget.map?.name ?? '');
  late final _imageUrl = TextEditingController(text: widget.map?.imageUrl ?? '');
  late MapType _type = widget.map?.type ?? MapType.control;
  late final Set<int> _selectedSeasons = widget.map == null ? widget.currentSeasons.map((season) => season.id).toSet() : {};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _slug.dispose();
    _name.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.map == null ? 'Add map' : 'Edit map'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _requiredField(_slug, 'Slug'),
                  _requiredField(_name, 'Name'),
                  DropdownButtonFormField<MapType>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'Map type'),
                    items: MapType.values
                        .where((type) => type != MapType.unknownDefaultOpenApi)
                        .map((type) => DropdownMenuItem(value: type, child: Text(_mapTypeLabel(type))))
                        .toList(),
                    onChanged: (type) => setState(() => _type = type ?? MapType.control),
                  ),
                  TextField(controller: _imageUrl, decoration: const InputDecoration(labelText: 'Image URL or asset path')),
                  _SeasonAttachmentPicker(
                    seasons: widget.currentSeasons,
                    selectedIds: _selectedSeasons,
                    onChanged: (id, selected) => setState(() {
                      selected ? _selectedSeasons.add(id) : _selectedSeasons.remove(id);
                    }),
                  ),
                  if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save')),
        ],
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).saveMap(
            id: widget.map?.id,
            slug: _slug.text,
            name: _name.text,
            type: _type,
            imageUrl: _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
            attachToSeasonIds: _selectedSeasons.toList(),
          );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (error) {
      setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class GameModeEditorDialog extends ConsumerStatefulWidget {
  const GameModeEditorDialog({this.mode, super.key});

  final GameModeDto? mode;

  @override
  ConsumerState<GameModeEditorDialog> createState() => _GameModeEditorDialogState();
}

class _GameModeEditorDialogState extends ConsumerState<GameModeEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _slug = TextEditingController(text: widget.mode?.slug ?? '');
  late final _name = TextEditingController(text: widget.mode?.name ?? '');
  late final _teamSize = TextEditingController(text: '${widget.mode?.teamSize ?? 5}');
  late final _displayOrder = TextEditingController(text: '${widget.mode?.displayOrder ?? 1}');
  late RankSystem _rankSystem = widget.mode?.rankSystem ?? RankSystem.standard;
  late final Set<QueueType> _allowedQueues =
      widget.mode?.allowedQueues.toSet() ?? {QueueType.tank, QueueType.damage, QueueType.support};
  late bool _isActive = widget.mode?.isActive ?? true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _slug.dispose();
    _name.dispose();
    _teamSize.dispose();
    _displayOrder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.mode == null ? 'Add game mode' : 'Edit game mode'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _requiredField(_slug, 'Slug'),
                  _requiredField(_name, 'Name'),
                  TextFormField(
                    controller: _teamSize,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Team size'),
                    validator: (value) => int.tryParse(value ?? '') == null ? 'Enter a team size.' : null,
                  ),
                  TextFormField(
                    controller: _displayOrder,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Display order'),
                    validator: (value) => int.tryParse(value ?? '') == null ? 'Enter a display order.' : null,
                  ),
                  DropdownButtonFormField<RankSystem>(
                    initialValue: _rankSystem,
                    decoration: const InputDecoration(labelText: 'Rank system'),
                    items: RankSystem.values
                        .where((system) => system != RankSystem.unknownDefaultOpenApi)
                        .map((system) => DropdownMenuItem(value: system, child: Text(system.name)))
                        .toList(),
                    onChanged: (value) => setState(() => _rankSystem = value ?? RankSystem.standard),
                  ),
                  const Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.only(top: 12), child: Text('Allowed queues'))),
                  for (final queue in QueueType.values.where((queue) => queue != QueueType.unknownDefaultOpenApi))
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_queueLabel(queue)),
                      value: _allowedQueues.contains(queue),
                      onChanged: (selected) => setState(() {
                        selected == true ? _allowedQueues.add(queue) : _allowedQueues.remove(queue);
                      }),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                  ),
                  if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save')),
        ],
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_allowedQueues.isEmpty) {
      setState(() => _error = 'Choose at least one allowed queue.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).saveMode(
            id: widget.mode?.id,
            mode: GameModeDto(
              id: widget.mode?.id ?? 0,
              slug: _slug.text.trim(),
              name: _name.text.trim(),
              teamSize: int.parse(_teamSize.text),
              rankSystem: _rankSystem,
              allowedQueues: _allowedQueues.toList(),
              displayOrder: int.parse(_displayOrder.text),
              isActive: _isActive,
            ),
          );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (error) {
      setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _SeasonAttachmentPicker extends StatelessWidget {
  const _SeasonAttachmentPicker({required this.seasons, required this.selectedIds, required this.onChanged});

  final List<SeasonDto> seasons;
  final Set<int> selectedIds;
  final void Function(int id, bool selected) onChanged;

  @override
  Widget build(BuildContext context) => ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: const Text('Attach to current seasons'),
        subtitle: Text('${selectedIds.length} selected'),
        children: [
          for (final season in seasons)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${season.gameModeName} · ${season.seasonGroupName}'),
              value: selectedIds.contains(season.id),
              onChanged: (value) => onChanged(season.id, value ?? false),
            ),
        ],
      );
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.title, required this.onAdd});

  final String title;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add')),
          ],
        ),
      );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 8),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
}

Widget _requiredField(TextEditingController controller, String label) => TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (value) => value == null || value.trim().isEmpty ? '$label is required.' : null,
    );

String _errorText(DioException error) {
  final data = error.response?.data;
  if (data is Map && data['detail'] is String) return data['detail'] as String;
  return error.message ?? 'The request could not be completed.';
}

String _roleLabel(Role role) => switch (role) {
      Role.tank => 'Tank',
      Role.damage => 'Damage',
      Role.support => 'Support',
      Role.unknownDefaultOpenApi => 'Unknown',
    };

String _queueLabel(QueueType queue) => switch (queue) {
      QueueType.tank => 'Tank',
      QueueType.damage => 'Damage',
      QueueType.support => 'Support',
      QueueType.open => 'Open',
      QueueType.unknownDefaultOpenApi => 'Unknown',
    };

String _mapTypeLabel(MapType type) => switch (type) {
      MapType.control => 'Control',
      MapType.escort => 'Escort',
      MapType.hybrid => 'Hybrid',
      MapType.push => 'Push',
      MapType.flashpoint => 'Flashpoint',
      MapType.clash => 'Clash',
      MapType.payloadRace => 'Payload Race',
      MapType.unknownDefaultOpenApi => 'Unknown',
    };

Future<bool> _confirmDelete(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Delete $name? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    ) ??
    false;

void _showError(BuildContext context, DioException error) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_errorText(error))));
}