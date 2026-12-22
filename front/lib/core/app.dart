import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/modes/presentation/mode_providers.dart';
import 'app_router.dart';

class OverwatchApp extends ConsumerStatefulWidget {
  const OverwatchApp({super.key});

  @override
  ConsumerState<OverwatchApp> createState() => _OverwatchAppState();
}

class _OverwatchAppState extends ConsumerState<OverwatchApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).initialize();
      ref.read(selectedModeProvider.notifier).restore();
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Overwatch Stat Tracker',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF99E1A)),
          useMaterial3: true,
        ),
        routerConfig: appRouter,
      );
}