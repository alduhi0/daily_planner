import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/challenge_provider.dart';
import '../providers/gym_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/plan_provider.dart';
import '../services/backup_service.dart';
import '../widgets/stats_report_sheet.dart';
import 'plan_draft_list_screen.dart';

enum _ChartType { bar, pie, line }

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  _ChartType _chartType = _ChartType.bar;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final planProvider = context.watch<PlanProvider>();
    final habitProvider = context.watch<HabitProvider>();
    final today = DateTime.now();

    final last7Days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));

    int plannedFor(DateTime d) =>
        planProvider.forDate(d).length + habitProvider.habitsForDate(d).length;
    int doneFor(DateTime d) =>
        planProvider.forDate(d).where((i) => i.isDone).length +
        habitProvider
            .habitsForDate(d)
            .where((h) => habitProvider.isDone(h.id, d))
            .length;

    final todayPlanned = plannedFor(today);
    final todayDone = doneFor(today);

    final weekPlanned = last7Days.fold<int>(0, (sum, d) => sum + plannedFor(d));
    final weekDone = last7Days.fold<int>(0, (sum, d) => sum + doneFor(d));

    final maxY = last7Days
        .map(plannedFor)
        .fold<int>(1, (max, v) => v > max ? v : max)
        .toDouble();

    return Scaffold(
      appBar: AppBar(
        title: Text(t.statsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_outlined),
            tooltip: t.myPlanButton,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlanDraftListScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: t.statToday,
                  value: todayPlanned == 0
                      ? '—'
                      : '$todayDone / $todayPlanned',
                  subtitle: todayPlanned == 0
                      ? t.noPlanned
                      : t.percentCompleted(((todayDone / todayPlanned) * 100).round()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: t.statThisWeek,
                  value: weekPlanned == 0 ? '—' : '$weekDone / $weekPlanned',
                  subtitle: weekPlanned == 0
                      ? t.noPlanned
                      : t.percentCompleted(((weekDone / weekPlanned) * 100).round()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SegmentedButton<_ChartType>(
            segments: [
              ButtonSegment(
                  value: _ChartType.bar,
                  icon: const Icon(Icons.bar_chart, size: 18),
                  label: Text(t.chartTypeBar)),
              ButtonSegment(
                  value: _ChartType.pie,
                  icon: const Icon(Icons.pie_chart_outline, size: 18),
                  label: Text(t.chartTypePie)),
              ButtonSegment(
                  value: _ChartType.line,
                  icon: const Icon(Icons.show_chart, size: 18),
                  label: Text(t.chartTypeLine)),
            ],
            selected: {_chartType},
            onSelectionChanged: (s) => setState(() => _chartType = s.first),
          ),
          const SizedBox(height: 16),
          if (_chartType == _ChartType.bar) ...[
            Text(t.last7Days, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: maxY + 1,
                  barGroups: List.generate(7, (i) {
                    final d = last7Days[i];
                    final planned = plannedFor(d).toDouble();
                    final done = doneFor(d).toDouble();
                    return BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: planned,
                        color: Colors.grey.shade300,
                        width: 14,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      BarChartRodData(
                        toY: done,
                        color: Colors.teal,
                        width: 14,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ]);
                  }),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final d = last7Days[value.toInt()];
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(DateFormat('E', locale).format(d),
                                style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: Colors.grey.shade300, label: t.legendPlanned),
                const SizedBox(width: 16),
                _LegendDot(color: Colors.teal, label: t.legendDone),
              ],
            ),
          ] else if (_chartType == _ChartType.pie) ...[
            Text(t.todayBreakdownLabel, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: todayPlanned == 0
                  ? Center(child: Text(t.noPlanned))
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            value: todayDone.toDouble(),
                            color: Colors.teal,
                            title: '$todayDone',
                            radius: 60,
                            titleStyle: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          if (todayPlanned - todayDone > 0)
                            PieChartSectionData(
                              value: (todayPlanned - todayDone).toDouble(),
                              color: Colors.grey.shade300,
                              title: '${todayPlanned - todayDone}',
                              radius: 60,
                              titleStyle: const TextStyle(
                                  color: Colors.black54, fontWeight: FontWeight.bold),
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendDot(color: Colors.teal, label: t.legendDone),
                const SizedBox(width: 16),
                _LegendDot(color: Colors.grey.shade300, label: t.remainingLabel),
              ],
            ),
          ] else ...[
            Text(t.completionTrendLabel, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 100,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final d = last7Days[value.toInt().clamp(0, 6)];
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(DateFormat('E', locale).format(d),
                                style: const TextStyle(fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: Colors.teal,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData:
                          BarAreaData(show: true, color: Colors.teal.withValues(alpha: 0.12)),
                      spots: List.generate(7, (i) {
                        final d = last7Days[i];
                        final planned = plannedFor(d);
                        final done = doneFor(d);
                        final pct = planned == 0 ? 0.0 : (done / planned) * 100;
                        return FlSpot(i.toDouble(), pct);
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(t.habitsSectionLabel, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...habitProvider.habits.map((h) {
            final rate = habitProvider.completionRate(h.id);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h.name),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: rate,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 28),
          Card(
            child: ListTile(
              leading: const Icon(Icons.summarize_outlined),
              title: Text(t.statsReportButton),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => const StatsReportSheet(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(t.backupSectionTitle,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: Text(t.backupButton),
                  subtitle: Text(t.backupHint),
                  onTap: _busy ? null : () => _runBackup(context, t),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_page_outlined),
                  title: Text(t.restoreButton),
                  subtitle: Text(t.restoreHint),
                  onTap: _busy ? null : () => _runRestore(context, t),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _runBackup(BuildContext context, AppLocalizations t) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final summary = await BackupService.exportBackup();
      messenger.showSnackBar(
        SnackBar(content: Text(t.backupDone(summary.totalRows))),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(t.backupFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runRestore(BuildContext context, AppLocalizations t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.restoreConfirmTitle),
        content: Text(t.restoreConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.restoreButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final summary = await BackupService.restoreBackup();
      if (summary == null) {
        messenger.showSnackBar(SnackBar(content: Text(t.restoreCancelled)));
        return;
      }
      // Reload every provider so the UI reflects the restored data at once.
      if (!mounted) return;
      await context.read<PlanProvider>().load();
      if (!mounted) return;
      await context.read<HabitProvider>().load();
      if (!mounted) return;
      await context.read<ChallengeProvider>().load();
      if (!mounted) return;
      await context.read<GymProvider>().load();
      messenger.showSnackBar(
        SnackBar(content: Text(t.restoreDone(summary.totalRows))),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(t.backupFailed(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  const _StatCard({required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
