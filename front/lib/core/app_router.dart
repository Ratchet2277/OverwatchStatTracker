import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/admin/presentation/admin_home_screen.dart';
import '../features/games/presentation/game_form_screen.dart';
import '../features/games/presentation/game_history_screen.dart';
import '../features/stats/presentation/dashboard_screen.dart';
import 'auth_gate.dart';
import 'player_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    ShellRoute(
      builder: (context, state, child) => AuthGate(child: PlayerShell(child: child)),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
        GoRoute(path: '/games', builder: (context, state) => const GameHistoryScreen()),
        GoRoute(path: '/games/new', builder: (context, state) => const GameFormScreen()),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AuthGate(adminOnly: true, child: AdminHomeScreen()),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page not found')),
    body: Center(child: Text(state.error?.toString() ?? 'The requested page does not exist.')),
  ),
);