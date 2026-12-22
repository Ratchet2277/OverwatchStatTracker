import 'package:flutter/material.dart';

import 'catalog_admin_tab.dart';
import 'season_group_admin_tab.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Administration', style: Theme.of(context).textTheme.headlineSmall),
              ),
            ),
            const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Heroes'),
                Tab(text: 'Maps'),
                Tab(text: 'Modes'),
                Tab(text: 'Season groups'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  HeroCatalogTab(),
                  MapCatalogTab(),
                  GameModeCatalogTab(),
                  SeasonGroupAdminTab(),
                ],
              ),
            ),
          ],
        ),
      );
}