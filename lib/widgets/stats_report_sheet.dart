import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/challenge_provider.dart';
import '../providers/gym_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/plan_provider.dart';
import '../services/stats_report_service.dart';

enum _Period { week, month, custom }

enum _ReportFormat { markdown, pdf }

class StatsReportSheet extends StatefulWidget {
  const StatsReportSheet({super.key});

  @override
  State<StatsReportSheet> createState() => _StatsReportSheetState();
}

class _StatsReportSheetState extends State<StatsReportSheet> {
  _Period _period = _Period.week;
  _ReportFormat _format = _ReportFormat.pdf;
  late DateTimeRange _customRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 6)),
    end: DateTime.now(),
  );
  bool _busy = false;

  DateTimeRange get _effectiveRange {
    final now = DateTime.now();
    switch (_period) {
      case _Period.week:
        return DateTimeRange(
            start: now.subtract(const Duration(days: 6)), end: now);
      case _Period.month:
        return DateTimeRange(
            start: now.subtract(const Duration(days: 29)), end: now);
      case _Period.custom:
        return _customRange;
    }
  }

  StatsReport _buildReport() {
    final range = _effectiveRange;
    return StatsReportService.build(
      start: range.start,
      end: range.end,
      planProvider: context.read<PlanProvider>(),
      habitProvider: context.read<HabitProvider>(),
      challengeProvider: context.read<ChallengeProvider>(),
      gymProvider: context.read<GymProvider>(),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final range = _effectiveRange;
    final fmt = DateFormat('yyyy-MM-dd', locale);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.statsReportTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text(t.periodLabel),
          const SizedBox(height: 6),
          SegmentedButton<_Period>(
            segments: [
              ButtonSegment(value: _Period.week, label: Text(t.periodWeek)),
              ButtonSegment(value: _Period.month, label: Text(t.periodMonth)),
              ButtonSegment(value: _Period.custom, label: Text(t.periodCustom)),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 1)),
                initialDateRange: _customRange,
              );
              if (picked != null) {
                setState(() {
                  _customRange = picked;
                  _period = _Period.custom;
                });
              }
            },
            icon: const Icon(Icons.date_range),
            label: Text('${fmt.format(range.start)} → ${fmt.format(range.end)}'),
          ),
          const SizedBox(height: 14),
          Text(t.exportFormatLabel),
          const SizedBox(height: 6),
          SegmentedButton<_ReportFormat>(
            segments: [
              ButtonSegment(value: _ReportFormat.pdf, label: Text(t.formatPdf)),
              ButtonSegment(
                  value: _ReportFormat.markdown, label: Text(t.formatMarkdown)),
            ],
            selected: {_format},
            onSelectionChanged: (s) => setState(() => _format = s.first),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                            final report = _buildReport();
                            if (_format == _ReportFormat.pdf) {
                              await StatsReportService.sharePdf(report);
                            } else {
                              await StatsReportService.shareMarkdown(report);
                            }
                          }),
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.ios_share),
                  label: Text(t.shareButton),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() =>
                          StatsReportService.printReport(_buildReport())),
                  icon: const Icon(Icons.print_outlined),
                  label: Text(t.printButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
