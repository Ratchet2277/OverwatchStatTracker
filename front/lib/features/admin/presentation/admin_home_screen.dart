import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_providers.dart';
import 'catalog_admin_tab.dart';
import 'development_test_games_tab.dart';
import 'season_group_admin_tab.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showTestData = ref
        .watch(adminTestGamesAvailableProvider)
        .maybeWhen(data: (available) => available, orElse: () => false);

    return DefaultTabController(
      length: showTestData ? 5 : 4,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Administration',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          TabBar(
            isScrollable: true,
            tabs: [
              const Tab(text: 'Heroes'),
              const Tab(text: 'Maps'),
              const Tab(text: 'Modes'),
              const Tab(text: 'Season groups'),
              if (showTestData) const Tab(text: 'Test data'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                const HeroCatalogTab(),
                const MapCatalogTab(),
                const GameModeCatalogTab(),
                const SeasonGroupAdminTab(),
                if (showTestData) const DevelopmentTestGamesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
