import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../modes/presentation/mode_providers.dart';
import '../domain/stats_models.dart';
import 'stats_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(selectedGameModeProvider);
    final season = ref.watch(selectedSeasonDataProvider);

    if (mode.isLoading || season.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (mode.hasError || season.hasError) {
      return _DashboardMessage(message: 'Statistics could not be loaded.');
    }
    if (mode.value == null || season.value == null) {
      return const _DashboardMessage(message: 'No season is available for this game mode yet.');
    }

    final seasonId = season.value!.id;
    final heroWinRate = ref.watch(heroWinRateProvider((seasonId: seasonId, queue: null)));
    final queueWinRate = ref.watch(queueWinRateProvider((seasonId: seasonId, queue: null)));
    final rankEvolution = ref.watch(rankEvolutionProvider((seasonId: seasonId, queue: null)));
    final averageProgress = ref.watch(averageProgressProvider((seasonId: seasonId, queue: null)));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(heroWinRateProvider((seasonId: seasonId, queue: null)));
        ref.invalidate(queueWinRateProvider((seasonId: seasonId, queue: null)));
        ref.invalidate(rankEvolutionProvider((seasonId: seasonId, queue: null)));
        ref.invalidate(averageProgressProvider((seasonId: seasonId, queue: null)));
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.maxWidth > 900 ? (constraints.maxWidth - 36) / 2 : constraints.maxWidth;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(season.value!.seasonGroupName, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('${mode.value!.name} · Started ${season.value!.startDate.toLocal().toString().split(' ').first}'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _AsyncChartCard(
                      title: 'Win rate by hero',
                      result: heroWinRate,
                      chartBuilder: (data) => _BarSeriesChart(data: data),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _AsyncChartCard(
                      title: 'Win rate by queue',
                      result: queueWinRate,
                      chartBuilder: (data) => _BarSeriesChart(data: data),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _AsyncChartCard(
                      title: 'Rank evolution',
                      result: rankEvolution,
                      chartBuilder: (data) => _RankLineChart(data: data),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _AverageProgressCard(result: averageProgress),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardMessage extends StatelessWidget {
  const _DashboardMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}

class _AsyncChartCard extends StatelessWidget {
  const _AsyncChartCard({required this.title, required this.result, required this.chartBuilder});

  final String title;
  final AsyncValue<SeriesDto> result;
  final Widget Function(SeriesDto data) chartBuilder;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 260,
                child: result.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => const Center(child: Text('Chart unavailable')),
                  data: chartBuilder,
                ),
              ),
            ],
          ),
        ),
      );
}

class _BarSeriesChart extends StatelessWidget {
  const _BarSeriesChart({required this.data});

  final SeriesDto data;

  @override
  Widget build(BuildContext context) {
    if (data.labels.isEmpty || data.series.isEmpty || data.series.first.values.isEmpty) {
      return const Center(child: Text('No games recorded yet.'));
    }

    final values = data.series.first.values;
    return BarChart(
      BarChartData(
        maxY: 100,
        minY: 0,
        barGroups: [
          for (var index = 0; index < data.labels.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: values[index],
                  color: Theme.of(context).colorScheme.primary,
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.labels.length) {
                  return const SizedBox.shrink();
                }
                final label = data.labels[index];
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RankLineChart extends StatelessWidget {
  const _RankLineChart({required this.data});

  final SeriesDto data;

  @override
  Widget build(BuildContext context) {
    if (data.labels.isEmpty || data.series.isEmpty || data.series.first.values.isEmpty) {
      return const Center(child: Text('No rank history recorded yet.'));
    }

    final values = data.series.first.values;
    final maxValue = values.reduce((left, right) => left > right ? left : right);
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxValue <= 0 ? 1 : maxValue * 1.1,
        lineBarsData: [
          LineChartBarData(
            spots: [for (var index = 0; index < values.length; index++) FlSpot(index.toDouble(), values[index])],
            isCurved: false,
            dotData: const FlDotData(show: false),
            color: Theme.of(context).colorScheme.primary,
            barWidth: 3,
          ),
        ],
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
      ),
    );
  }
}

class _AverageProgressCard extends StatelessWidget {
  const _AverageProgressCard({required this.result});

  final AsyncValue<AverageProgressDto> result;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Average rank progress', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              SizedBox(
                height: 228,
                child: result.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => const Center(child: Text('Progress unavailable')),
                  data: (progress) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ProgressValue(label: 'Per win', value: progress.averageWin, color: Colors.green),
                      const SizedBox(height: 20),
                      _ProgressValue(label: 'Per loss', value: progress.averageLoss, color: Colors.red),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _ProgressValue extends StatelessWidget {
  const _ProgressValue({required this.label, required this.value, required this.color});

  final String label;
  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label),
          Text(
            value == null ? '—' : '${value! >= 0 ? '+' : ''}${value!.toStringAsFixed(1)}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color),
          ),
        ],
      );
}