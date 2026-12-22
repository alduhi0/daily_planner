import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../db/database_helper.dart';
import 'text_file_sharer.dart';

/// Every table the app owns. Order matters on restore only in the sense that
/// each table is wiped and refilled independently; there are no FK constraints.
const _backupTables = [
  'plan_items',
  'habits',
  'habit_logs',
  'challenges',
  'challenge_tasks',
  'challenge_logs',
  'exercises',
  'workout_sessions',
  'workout_sets',
  'plan_drafts',
  'plan_draft_items',
];

class BackupSummary {
  final Map<String, int> rowsPerTable;
  const BackupSummary(this.rowsPerTable);

  int get totalRows =>
      rowsPerTable.values.fold(0, (sum, count) => sum + count);
}

class BackupService {
  /// Dumps every table to a JSON file and opens the system share sheet so the
  /// user can put it in Drive, send it to themselves, or save it locally.
  static Future<BackupSummary> exportBackup() async {
    final db = await DatabaseHelper.instance.database;

    final tables = <String, List<Map<String, Object?>>>{};
    final counts = <String, int>{};
    for (final table in _backupTables) {
      final rows = await db.query(table);
      tables[table] = rows;
      counts[table] = rows.length;
    }

    final payload = {
      'formatVersion': 1,
      'app': 'daily_planner',
      'exportedAt': DateTime.now().toIso8601String(),
      'tables': tables,
    };

    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    await shareTextFile(
      content: const JsonEncoder.withIndent('  ').convert(payload),
      filename: 'daily_planner_backup_$stamp.json',
      text: 'Daily Planner backup',
      mimeType: 'application/json',
    );
    return BackupSummary(counts);
  }

  /// Lets the user pick a previously exported file and replaces all local data
  /// with its contents. Returns null if the user cancelled the file picker.
  static Future<BackupSummary?> restoreBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: kIsWeb,
    );
    if (picked == null) return null;

    final String raw;
    if (kIsWeb) {
      // Browsers expose the bytes only; reading `path` throws there.
      final bytes = picked.files.single.bytes;
      if (bytes == null) return null;
      raw = utf8.decode(bytes);
    } else {
      final path = picked.files.single.path;
      if (path == null) return null;
      raw = await File(path).readAsString();
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map || decoded['tables'] is! Map) {
      throw const FormatException('Not a Daily Planner backup file');
    }
    final tables = (decoded['tables'] as Map).cast<String, dynamic>();

    final db = await DatabaseHelper.instance.database;
    final counts = <String, int>{};

    await db.transaction((txn) async {
      for (final table in _backupTables) {
        // Skip tables absent from older backups rather than wiping them.
        if (!tables.containsKey(table)) continue;
        await txn.delete(table);
        final rows = (tables[table] as List).cast<dynamic>();
        for (final row in rows) {
          await txn.insert(table, (row as Map).cast<String, Object?>());
        }
        counts[table] = rows.length;
      }
    });

    return BackupSummary(counts);
  }
}
