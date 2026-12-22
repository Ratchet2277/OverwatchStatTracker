import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:overwatch_tracker/features/games/domain/game_models.dart';
import 'package:overwatch_tracker/features/games/presentation/game_form_screen.dart';
import 'package:overwatch_tracker/features/modes/presentation/mode_providers.dart';
import 'package:overwatch_tracker/core/player_shell.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the mode selector persists the selected mode', (tester) async {
    final modes = [
      _mode(id: 1, slug: '5v5-role-queue', name: '5v5 Role Queue'),
      _mode(id: 3, slug: 'stadium', name: 'Stadium', rankSystem: RankSystem.stadium),
    ];
    final container = ProviderContainer(
      overrides: [gameModesProvider.overrideWith((ref) async => modes)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(appBar: AppBar(actions: const [GameModeSelector()])),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('5v5 Role Queue'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stadium').last);
    await tester.pumpAndSettle();

    expect(container.read(selectedModeProvider), 'stadium');
  });

  testWidgets('the game form shows only the selected season pools', (tester) async {
    final mode = _mode(id: 3, slug: 'stadium', name: 'Stadium', rankSystem: RankSystem.stadium);
    final season = _season();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedGameModeProvider.overrideWith((ref) async => mode),
          selectedSeasonDataProvider.overrideWith((ref) async => season),
        ],
        child: const MaterialApp(home: GameFormScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arena Victoriae'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Hudson'), findsNothing);
    expect(find.byType(FilterChip), findsOneWidget);
  });
}

GameMode _mode({required int id, required String slug, required String name, RankSystem rankSystem = RankSystem.standard}) =>
    GameMode(
      id: id,
      slug: slug,
      name: name,
      teamSize: 5,
      rankSystem: rankSystem,
      allowedQueues: {QueueType.tank},
      displayOrder: 1,
      isActive: true,
    );

SeasonDto _season() => SeasonDto(
      id: 1,
      seasonGroupId: 1,
      gameModeId: 3,
      gameModeSlug: 'stadium',
      gameModeName: 'Stadium',
      seasonGroupName: 'Saison 6',
      number: 6,
      startDate: DateTime(2026, 12, 8),
      endDate: null,
      heroPool: [
        const HeroDto(
          id: 1,
          slug: 'ana',
          name: 'Ana',
          role: HeroRole.support,
          subRole: null,
          imageUrl: null,
        ),
      ],
      mapPool: [
        const MapDto(
          id: 1,
          slug: 'arena-victoriae',
          name: 'Arena Victoriae',
          type: MapType.control,
          imageUrl: null,
        ),
      ],
    );
