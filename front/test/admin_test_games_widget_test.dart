import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:overwatch_tracker/features/admin/data/admin_repository.dart';
import 'package:overwatch_tracker/features/admin/presentation/admin_home_screen.dart';
import 'package:overwatch_tracker/features/admin/presentation/admin_providers.dart';
import 'package:overwatch_tracker/features/admin/presentation/development_test_games_tab.dart';
import 'package:overwatch_tracker/features/modes/presentation/mode_providers.dart';

void main() {
  testWidgets(
    'development test-data tab is shown only when the API reports Development',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminTestGamesAvailableProvider.overrideWith((ref) async => false),
            adminHeroesProvider.overrideWith((ref) async => []),
            adminMapsProvider.overrideWith((ref) async => []),
            adminModesProvider.overrideWith((ref) async => []),
            adminSeasonGroupsProvider.overrideWith((ref) async => []),
          ],
          child: const MaterialApp(home: Scaffold(body: AdminHomeScreen())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Test data'), findsNothing);
    },
  );

  testWidgets('development test-data tab is visible when the API enables it', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminTestGamesAvailableProvider.overrideWith((ref) async => true),
          adminHeroesProvider.overrideWith((ref) async => []),
          adminMapsProvider.overrideWith((ref) async => []),
          adminModesProvider.overrideWith((ref) async => []),
          adminSeasonGroupsProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: Scaffold(body: AdminHomeScreen())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test data'), findsOneWidget);
  });

  testWidgets('admin test-data tab confirms and submits a bounded game count', (
    tester,
  ) async {
    final repository = _MockAdminRepository();
    when(
      () => repository.generateTestGames(seasonId: 42, count: 5),
    ).thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminRepositoryProvider.overrideWithValue(repository),
          selectedSeasonProvider.overrideWith(_SelectedSeasonController.new),
        ],
        child: const MaterialApp(
          home: Scaffold(body: DevelopmentTestGamesTab()),
        ),
      ),
    );

    await tester.tap(find.text('Generate test games'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This permanently adds games to your account. Choose between 1 and 500 games.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '5');
    await tester.tap(find.text('Generate'));
    await tester.pumpAndSettle();

    verify(
      () => repository.generateTestGames(seasonId: 42, count: 5),
    ).called(1);
    expect(find.text('Created 5 test games.'), findsOneWidget);
  });
}

class _MockAdminRepository extends Mock implements AdminRepository {}

class _SelectedSeasonController extends SelectedSeasonController {
  @override
  int? build() => 42;
}
