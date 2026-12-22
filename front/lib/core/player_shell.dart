import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/modes/presentation/mode_providers.dart';

class PlayerShell extends ConsumerWidget {
  const PlayerShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final path = GoRouterState.of(context).uri.path;
    final selectedIndex = path.startsWith('/games') ? 1 : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Overwatch Stat Tracker'),
        actions: [
          const GameModeSelector(),
          const SizedBox(width: 12),
          const GameSeasonSelector(),
          const SizedBox(width: 16),
          if (auth.user != null) Center(child: Text(auth.user!.displayName ?? auth.user!.email)),
          if (auth.isAdmin)
            IconButton(
              tooltip: 'Administration',
              onPressed: () => context.go('/admin'),
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => context.go(index == 0 ? '/' : '/games'),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.sports_esports_outlined), label: 'Games'),
        ],
      ),
    );
  }
}

class GameModeSelector extends ConsumerWidget {
  const GameModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modes = ref.watch(gameModesProvider);
    final selectedMode = ref.watch(selectedModeProvider);
    return modes.when(
      loading: () => const SizedBox(width: 140, child: LinearProgressIndicator()),
      error: (error, stackTrace) => const Text('Modes unavailable'),
      data: (items) {
        if (items.isEmpty) {
          return const Text('No game modes');
        }

        final value = items.any((mode) => mode.slug == selectedMode) ? selectedMode : items.first.slug;
        return SizedBox(
          width: 170,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map((mode) => DropdownMenuItem(value: mode.slug, child: Text(mode.name, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (slug) {
                if (slug != null) {
                  ref.read(selectedModeProvider.notifier).select(slug);
                  ref.invalidate(selectedSeasonDataProvider);
                }
              },
            ),
          ),
        );
      },
    );
  }
}

class GameSeasonSelector extends ConsumerWidget {
  const GameSeasonSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(selectedGameModeProvider);
    return mode.when(
      loading: () => const SizedBox(width: 130, child: LinearProgressIndicator()),
      error: (error, stackTrace) => const Text('Seasons unavailable'),
      data: (selectedMode) {
        if (selectedMode == null) {
          return const Text('No season');
        }

        final seasons = ref.watch(modeSeasonsProvider(selectedMode.id));
        final selectedSeasonData = ref.watch(selectedSeasonDataProvider);
        final restoredSeasonId = selectedSeasonData.maybeWhen(
          data: (season) => season?.id,
          orElse: () => null,
        );
        final selectedSeasonId = restoredSeasonId ?? ref.watch(selectedSeasonProvider);
        return seasons.when(
          loading: () => const SizedBox(width: 130, child: LinearProgressIndicator()),
          error: (error, stackTrace) => const Text('Seasons unavailable'),
          data: (items) {
            if (items.isEmpty) {
              return const Text('No season');
            }

            final value = items.any((season) => season.id == selectedSeasonId) ? selectedSeasonId : null;
            return SizedBox(
              width: 170,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: value,
                  hint: const Text('Select season'),
                  isExpanded: true,
                  items: items
                      .map((season) => DropdownMenuItem(
                            value: season.id,
                            child: Text('${season.seasonGroupName} · ${season.gameModeName}', overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (seasonId) async {
                    await ref.read(selectedSeasonProvider.notifier).select(selectedMode.slug, seasonId);
                    ref.invalidate(selectedSeasonDataProvider);
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}