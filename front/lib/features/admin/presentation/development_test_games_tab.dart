import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/presentation/game_providers.dart';
import '../../modes/presentation/mode_providers.dart';
import '../../stats/presentation/stats_providers.dart';
import 'admin_providers.dart';

class DevelopmentTestGamesTab extends ConsumerStatefulWidget {
  const DevelopmentTestGamesTab({super.key});

  @override
  ConsumerState<DevelopmentTestGamesTab> createState() =>
      _DevelopmentTestGamesTabState();
}

class _DevelopmentTestGamesTabState
    extends ConsumerState<DevelopmentTestGamesTab> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final seasonId = ref.watch(selectedSeasonProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Development test data',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Generated games are saved permanently for your account and affect its history and statistics. '
                  'The selected season and its current pools will be used.',
                ),
                const SizedBox(height: 20),
                if (seasonId == null)
                  const Text(
                    'Select a season in the top bar before generating games.',
                  ),
                FilledButton.icon(
                  onPressed: seasonId == null || _isGenerating
                      ? null
                      : () => _confirmAndGenerate(seasonId),
                  icon: _isGenerating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: const Text('Generate test games'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndGenerate(int seasonId) async {
    final count = await showDialog<int>(
      context: context,
      builder: (_) => const _GenerateTestGamesDialog(),
    );
    if (count == null || !mounted) return;

    setState(() => _isGenerating = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .generateTestGames(seasonId: seasonId, count: count);
      ref.invalidate(gamesProvider);
      ref.invalidate(heroWinRateProvider);
      ref.invalidate(queueWinRateProvider);
      ref.invalidate(rankEvolutionProvider);
      ref.invalidate(averageProgressProvider);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Created $count test games.')));
      }
    } on DioException catch (error) {
      if (mounted) {
        final detail =
            (error.response?.data as Map<String, dynamic>?)?['detail'] ??
            error.message;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate test games: $detail')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }
}

class _GenerateTestGamesDialog extends StatefulWidget {
  const _GenerateTestGamesDialog();

  @override
  State<_GenerateTestGamesDialog> createState() =>
      _GenerateTestGamesDialogState();
}

class _GenerateTestGamesDialogState extends State<_GenerateTestGamesDialog> {
  final _countController = TextEditingController(text: '20');
  String? _error;

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Generate test games?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'This permanently adds games to your account. Choose between 1 and 500 games.',
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _countController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Number of games',
            errorText: _error,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Generate')),
    ],
  );

  void _submit() {
    final count = int.tryParse(_countController.text);
    if (count == null || count < 1 || count > 500) {
      setState(() => _error = 'Enter a number from 1 to 500.');
      return;
    }
    Navigator.pop(context, count);
  }
}
