import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref.read(authProvider.notifier).login(_emailController.text.trim(), _passwordController.text);
    if (mounted && ref.read(authProvider).isAuthenticated) {
      context.go('/');
    }
  }

  Future<void> _loginWithOidc() async {
    await ref.read(authProvider.notifier).loginWithOidc();
    if (mounted && ref.read(authProvider).isAuthenticated) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final config = auth.config;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Overwatch Stat Tracker', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    const Text('Sign in to view your ranked history and statistics.'),
                    const SizedBox(height: 24),
                    if (config?.localEnabled ?? false) ...[
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                        validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email.' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                        validator: (value) => value == null || value.isEmpty ? 'Enter your password.' : null,
                        onFieldSubmitted: (_) => _login(),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: auth.isLoading ? null : _login,
                        child: const Text('Sign in'),
                      ),
                      if (config?.registrationEnabled ?? false)
                        TextButton(
                          onPressed: auth.isLoading ? null : () => context.go('/register'),
                          child: const Text('Create an account'),
                        ),
                    ],
                    if (config?.localEnabled == true && config?.oidcEnabled == true)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('or', textAlign: TextAlign.center),
                      ),
                    if (config?.oidcEnabled ?? false)
                      OutlinedButton.icon(
                        onPressed: auth.isLoading ? null : _loginWithOidc,
                        icon: const Icon(Icons.open_in_new),
                        label: Text('Continue with ${config?.oidcDisplayName ?? 'OpenID Connect'}'),
                      ),
                    if (auth.error != null) ...[
                      const SizedBox(height: 16),
                      Text(auth.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ],
                    if (auth.isLoading) ...[
                      const SizedBox(height: 16),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}