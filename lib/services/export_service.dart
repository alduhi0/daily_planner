import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/exercise.dart';
import '../providers/gym_provider.dart';
import 'pdf_fonts.dart';

class ExportService {
  /// Builds a Markdown report of workout sessions for [exercises] within
  /// [start]..[end] (inclusive), grouped by exercise then by date.
  static String buildMarkdown({
    required GymProvider provider,
    required List<Exercise> exercises,
    required DateTime start,
    required DateTime end,
  }) {
    if (start.isAfter(end)) {
      final tmp = start;
      start = end;
      end = tmp;
    }
    final startKey = DateFormat('yyyy-MM-dd').format(start);
    final endKey = DateFormat('yyyy-MM-dd').format(end);

    final buffer = StringBuffer();
    buffer.writeln('# سجل التمارين');
    buffer.writeln('$startKey → $endKey');
    buffer.writeln();

    for (final exercise in exercises) {
      final sessions = provider.sessionsFor(exercise.id).where((s) {
        return s.date.compareTo(startKey) >= 0 && s.date.compareTo(endKey) <= 0;
      }).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      if (sessions.isEmpty) continue;

      buffer.writeln('## ${exercise.name}');
      for (final session in sessions) {
        final sets = provider.setsFor(session.id);
        final volume = provider.sessionVolume(session.id);
        buffer.writeln();
        buffer.writeln('### ${session.date}');
        for (final s in sets) {
          final failureMark = s.toFailure ? ' (فشل عضلي)' : '';
          buffer.writeln('- مجموعة ${s.setNumber}: ${s.reps} تكرار × ${s.weight} كجم$failureMark');
        }
        buffer.writeln('- **الحجم الكلي:** ${volume.toStringAsFixed(1)} كجم');
      }
      buffer.writeln();
    }

    return buffer.toString();
  }

  static Future<void> shareMarkdown(String markdown, String filenameBase) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filenameBase.md');
    await file.writeAsString(markdown);
    await Share.shareXFiles([XFile(file.path)], text: filenameBase);
  }

  static Future<void> sharePdf({
    required GymProvider provider,
    required List<Exercise> exercises,
    required DateTime start,
    required DateTime end,
    required String filenameBase,
  }) async {
    if (start.isAfter(end)) {
      final tmp = start;
      start = end;
      end = tmp;
    }
    final startKey = DateFormat('yyyy-MM-dd').format(start);
    final endKey = DateFormat('yyyy-MM-dd').format(end);
    final theme = await PdfFonts.arabicTheme();
    final doc = pw.Document(theme: theme);
    final dateRangeLabel = '$startKey ← $endKey';

    final sections = <pw.Widget>[];
    for (final exercise in exercises) {
      final sessions = provider.sessionsFor(exercise.id).where((s) {
        return s.date.compareTo(startKey) >= 0 && s.date.compareTo(endKey) <= 0;
      }).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      if (sessions.isEmpty) continue;

      sections.add(pw.SizedBox(height: 14));
      sections.add(pw.Text(exercise.name,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)));

      for (final session in sessions) {
        final sets = provider.setsFor(session.id);
        final volume = provider.sessionVolume(session.id);
        sections.add(pw.SizedBox(height: 6));
        sections.add(pw.Text(session.date,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)));
        for (final s in sets) {
          final failureMark = s.toFailure ? ' (فشل عضلي)' : '';
          sections.add(pw.Text(
              '- مجموعة ${s.setNumber}: ${s.reps} تكرار × ${s.weight} كجم$failureMark'));
        }
        sections.add(pw.Text('الحجم الكلي: ${volume.toStringAsFixed(1)} كجم'));
      }
    }

    doc.addPage(
      pw.MultiPage(
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Text('سجل التمارين',
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.Text(dateRangeLabel,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
          ...sections,
        ],
      ),
    );

    await Printing.sharePdf(bytes: await doc.save(), filename: '$filenameBase.pdf');
  }
}
