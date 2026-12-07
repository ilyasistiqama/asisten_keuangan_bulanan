import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repository.dart';
import '../util/format.dart';

/// Backup files and CSV exports, shared through the Android share sheet.
abstract final class FileExchange {
  static String _stamp() {
    final n = DateTime.now();
    String two(int x) => x.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}-${two(n.hour)}${two(n.minute)}';
  }

  static Future<void> _share(String fileName, String content, String title) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(content, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], title: title));
  }

  /// Exports a backup and opens the share sheet (save to Drive, send to WA, …).
  static Future<void> backup(Repository repo) async {
    await _share('backup-keuangan-${_stamp()}.json', await repo.exportJson(), 'Backup Asisten Keuangan');
    await repo.setSetting(SettingKey.lastBackupAt, DateTime.now().toIso8601String());
  }

  /// Lets the user pick a backup file. Returns its content, or null if cancelled.
  static Future<String?> pickBackup() async {
    final f = await FilePicker.pickFile(dialogTitle: 'Pilih file backup (.json)');
    if (f == null) return null;
    return utf8.decode(await f.readAsBytes());
  }

  static Future<void> exportCsv(Repository repo, {int? cycleId, required String fileName}) async {
    final envelopes = {for (final e in await repo.envelopes()) e.id: e};
    final groups = {for (final g in await repo.groups()) g.id: g};
    final rows = await repo.searchExpenses(cycleId: cycleId);
    String esc(String s) => '"${s.replaceAll('"', '""')}"';
    final b = StringBuffer('Tanggal,Kelompok,Pos,Nominal,Catatan,Jenis\n');
    for (final e in rows.reversed) {
      final env = envelopes[e.envelopeId];
      b.writeln(
        [
          esc(formatDateTime(e.date)),
          esc(groups[env?.groupId]?.name ?? ''),
          esc(env?.name ?? ''),
          e.amount,
          esc(e.note),
          e.kind.name,
        ].join(','),
      );
    }
    await _share('$fileName-${_stamp()}.csv', b.toString(), 'Export CSV');
  }
}
