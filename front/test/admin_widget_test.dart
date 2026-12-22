import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overwatch_tracker/core/auth_gate.dart';
import 'package:overwatch_tracker/features/admin/data/admin_repository.dart';
import 'package:overwatch_tracker/features/admin/presentation/season_group_admin_tab.dart';
import 'package:overwatch_tracker/features/auth/domain/auth_models.dart';
import 'package:overwatch_tracker/features/auth/presentation/auth_controller.dart';
import 'package:overwatch_tracker/features/games/domain/game_models.dart';

void main() {
  testWidgets('admin route guard rejects authenticated non-admin users', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith(_NonAdminAuthController.new)],
        child: const MaterialApp(home: AuthGate(adminOnly: true, child: Text('Admin content'))),
      ),
    );

    expect(find.text('Administrator access is required.'), findsOneWidget);
    expect(find.text('Admin content'), findsNothing);
  });

  testWidgets('season group draft allows excluding a mode and unchecking a hero', (tester) async {
    final modeDrafts = [
      const AdminSeasonDraft(
        modeId: 1,
        modeSlug: '5v5-role-queue',
        modeName: '5v5 Role Queue',
        include: true,
        heroIds: [1],
        mapIds: [1],
      ),
      const AdminSeasonDraft(
        modeId: 3,
        modeSlug: 'stadium',
        modeName: 'Stadium',
        include: true,
        heroIds: [1],
        mapIds: [1],
      ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => SeasonGroupWizardDialog(
                      drafts: modeDrafts,
                      heroes: const [
                        HeroDto(
                          id: 1,
                          slug: 'ana',
                          name: 'Ana',
                          role: HeroRole.support,
                          subRole: null,
                          imageUrl: null,
                        ),
                      ],
                      maps: const [
                        MapDto(
                          id: 1,
                          slug: 'ilios',
                          name: 'Ilios',
                          type: MapType.control,
                          imageUrl: null,
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Open wizard'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open wizard'));
    await tester.pumpAndSettle();

    final anaChip = find.widgetWithText(FilterChip, 'Ana');
    expect(tester.widget<FilterChip>(anaChip).selected, isTrue);
    await tester.tap(anaChip);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(anaChip).selected, isFalse);

    await tester.tap(find.text('✓ Stadium'));
    await tester.pumpAndSettle();
    final includeMode = find.widgetWithText(SwitchListTile, 'Include Stadium');
    expect(tester.widget<SwitchListTile>(includeMode).value, isTrue);
    await tester.tap(includeMode);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(includeMode).value, isFalse);
  });
}

class _NonAdminAuthController extends AuthController {
  @override
  AuthState build() => const AuthState(
        config: AuthConfig(localEnabled: true, registrationEnabled: false, oidcEnabled: false, oidcDisplayName: null),
        user: AuthUser(id: 'user-id', email: 'player@example.test', displayName: null, roles: []),
      );
}
