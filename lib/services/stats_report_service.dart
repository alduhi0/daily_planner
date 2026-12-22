import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/challenge_provider.dart';
import '../providers/gym_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/plan_provider.dart';
import 'pdf_fonts.dart';

/// One day's roll-up used by both the Markdown and PDF renderers.
class _DayRow {
  final DateTime date;
  final int planned;
  final int done;
  const _DayRow(this.date, this.planned, this.done);

  int get percent => planned == 0 ? 0 : ((done / planned) * 100).round();
}

class StatsReport {
  final DateTime start;
  final DateTime end;
  final List<_DayRow> days;
  final List<({String name, int rate, int streak})> habits;
  final int totalPlanned;
  final int totalDone;
  final int workoutSessions;
  final double workoutVolume;

  const StatsReport({
    required this.start,
    required this.end,
    required this.days,
    required this.habits,
    required this.totalPlanned,
    required this.totalDone,
    required this.workoutSessions,
    required this.workoutVolume,
  });

  int get overallPercent =>
      totalPlanned == 0 ? 0 : ((totalDone / totalPlanned) * 100).round();
}

class StatsReportService {
  static String _key(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static StatsReport build({
    required DateTime start,
    required DateTime end,
    required PlanProvider planProvider,
    required HabitProvider habitProvider,
    required ChallengeProvider challengeProvider,
    required GymProvider gymProvider,
  }) {
    if (start.isAfter(end)) {
      final tmp = start;
      start = end;
      end = tmp;
    }

    final dayCount = end.difference(start).inDays + 1;
    final days = <_DayRow>[];
    var totalPlanned = 0;
    var totalDone = 0;

    for (var i = 0; i < dayCount; i++) {
      final d = DateTime(start.year, start.month, start.day + i);

      final items = planProvider.forDate(d);
      final habitsDue = habitProvider.habitsForDate(d);
      final challengeTasks = challengeProvider.tasksForDate(d);

      final planned = items.length + habitsDue.length + challengeTasks.length;
      final done = items.where((i) => i.isDone).length +
          habitsDue.where((h) => habitProvider.isDone(h.id, d)).length +
          challengeTasks
              .where((ct) => challengeProvider.isTaskDone(ct.task.id, d))
              .length;

      totalPlanned += planned;
      totalDone += done;
      days.add(_DayRow(d, planned, done));
    }

    final habits = habitProvider.habits
        .map((h) => (
              name: h.name,
              rate: (habitProvider.completionRate(h.id, days: dayCount) * 100)
                  .round(),
              streak: habitProvider.currentStreak(h.id),
            ))
        .toList();

    final startKey = _key(start);
    final endKey = _key(end);
    var sessions = 0;
    var volume = 0.0;
    for (final exercise in gymProvider.exercises) {
      for (final s in gymProvider.sessionsFor(exercise.id)) {
        if (s.date.compareTo(startKey) >= 0 && s.date.compareTo(endKey) <= 0) {
          sessions++;
          volume += gymProvider.sessionVolume(s.id);
        }
      }
    }

    return StatsReport(
      start: start,
      end: end,
      days: days,
      habits: habits,
      totalPlanned: totalPlanned,
      totalDone: totalDone,
      workoutSessions: sessions,
      workoutVolume: volume,
    );
  }

  static String buildMarkdown(StatsReport r) {
    final b = StringBuffer();
    b.writeln('# تقرير الإحصائيات');
    b.writeln('${_key(r.start)} → ${_key(r.end)}');
    b.writeln();
    b.writeln('## الملخص');
    b.writeln('- **المخطط:** ${r.totalPlanned}');
    b.writeln('- **المنجز:** ${r.totalDone}');
    b.writeln('- **نسبة الإنجاز:** ${r.overallPercent}%');
    b.writeln('- **جلسات النادي:** ${r.workoutSessions}');
    b.writeln('- **إجمالي الحجم:** ${r.workoutVolume.toStringAsFixed(1)} كجم');
    b.writeln();

    b.writeln('## التفصيل اليومي');
    b.writeln();
    b.writeln('| اليوم | مخطط | منجز | النسبة |');
    b.writeln('|---|---|---|---|');
    for (final d in r.days) {
      b.writeln('| ${_key(d.date)} | ${d.planned} | ${d.done} | ${d.percent}% |');
    }
    b.writeln();

    if (r.habits.isNotEmpty) {
      b.writeln('## العادات');
      b.writeln();
      b.writeln('| العادة | الالتزام | السلسلة |');
      b.writeln('|---|---|---|');
      for (final h in r.habits) {
        b.writeln('| ${h.name} | ${h.rate}% | ${h.streak} |');
      }
      b.writeln();
    }

    return b.toString();
  }

  static Future<void> shareMarkdown(StatsReport r) async {
    final dir = await getTemporaryDirectory();
    final name = 'stats_${_key(r.start)}_${_key(r.end)}';
    final file = File('${dir.path}/$name.md');
    await file.writeAsString(buildMarkdown(r));
    await Share.shareXFiles([XFile(file.path)], text: name);
  }

  /// Builds the Arabic PDF document shared by both export and print.
  static Future<pw.Document> _buildPdf(StatsReport r) async {
    final theme = await PdfFonts.arabicTheme();
    final doc = pw.Document(theme: theme);
    final range = '${_key(r.start)} ← ${_key(r.end)}';

    doc.addPage(
      pw.MultiPage(
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Text('تقرير الإحصائيات',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.Text(range,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          pw.SizedBox(height: 16),
          pw.Text('الملخص',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.Text('المخطط: ${r.totalPlanned}'),
          pw.Text('المنجز: ${r.totalDone}'),
          pw.Text('نسبة الإنجاز: ${r.overallPercent}%'),
          pw.Text('جلسات النادي: ${r.workoutSessions}'),
          pw.Text('إجمالي الحجم: ${r.workoutVolume.toStringAsFixed(1)} كجم'),
          pw.SizedBox(height: 18),
          pw.Text('التفصيل اليومي',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['النسبة', 'منجز', 'مخطط', 'اليوم'],
            cellAlignment: pw.Alignment.center,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            data: r.days
                .map((d) => [
                      '${d.percent}%',
                      '${d.done}',
                      '${d.planned}',
                      _key(d.date),
                    ])
                .toList(),
          ),
          if (r.habits.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text('العادات',
                style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: const ['السلسلة', 'الالتزام', 'العادة'],
              cellAlignment: pw.Alignment.center,
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              data: r.habits
                  .map((h) => ['${h.streak}', '${h.rate}%', h.name])
                  .toList(),
            ),
          ],
        ],
      ),
    );
    return doc;
  }

  static Future<void> sharePdf(StatsReport r) async {
    final doc = await _buildPdf(r);
    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'stats_${_key(r.start)}_${_key(r.end)}.pdf',
    );
  }

  /// Opens the system print dialog directly.
  static Future<void> printReport(StatsReport r) async {
    final doc = await _buildPdf(r);
    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }
}
