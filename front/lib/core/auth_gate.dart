import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({required this.child, this.adminOnly = false, super.key});

  final Widget child;
  final bool adminOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth.isLoading || auth.config == null && auth.error == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    if (adminOnly && !auth.isAdmin) {
      return const Scaffold(body: Center(child: Text('Administrator access is required.')));
    }

    return child;
  }
}