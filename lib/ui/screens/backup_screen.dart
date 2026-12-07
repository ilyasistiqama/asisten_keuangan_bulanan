import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repository.dart';
import '../../services/file_exchange.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../common.dart';
import '../help.dart';
import '../labels.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(repositoryProvider);
    final last = DateTime.tryParse(ref.watch(settingProvider(SettingKey.lastBackupAt)).value ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('Backup & pulihkan'), actions: const [HelpButton(Help.backup)]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Semua data hanya tersimpan di HP ini. Kalau aplikasi terhapus atau HP rusak, '
            'data hanya bisa kembali dari file backup.',
          ),
          const SizedBox(height: 8),
          Text(last == null ? 'Belum pernah backup.' : 'Backup terakhir: ${formatDateTime(last)}'),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => attempt(context, () => FileExchange.backup(repo)),
            icon: const Icon(Icons.backup_outlined),
            label: const Text('Backup sekarang'),
          ),
          const SizedBox(height: 8),
          const Text('Pilih Google Drive atau kirim ke chat sendiri dari menu bagikan.'),
          const Divider(height: 48),
          OutlinedButton.icon(
            onPressed: () => _restore(context, ref),
            icon: const Icon(Icons.restore),
            label: const Text('Pulihkan dari file backup'),
          ),
          const SizedBox(height: 8),
          const Text('Seluruh data di HP ini akan diganti dengan isi file backup.'),
        ],
      ),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(repositoryProvider);
    String? content;
    if (!await attempt(context, () async => content = await FileExchange.pickBackup())) return;
    if (content == null || !context.mounted) return;
    final ok = await confirm(
      context,
      title: 'Ganti semua data?',
      message: 'Data di HP ini akan dihapus dan diganti isi backup. Tidak bisa dibatalkan.',
      confirmLabel: 'Pulihkan',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    if (await attempt(context, () => repo.importJson(content!)) && context.mounted) {
      await ref.read(reminderProvider).reschedule(repo);
      if (context.mounted) showMessage(context, 'Data berhasil dipulihkan');
    }
  }
}

/// Lists cycles older than a year; backup first, then delete on request.
class RetentionScreen extends ConsumerStatefulWidget {
  const RetentionScreen({super.key});

  @override
  ConsumerState<RetentionScreen> createState() => _RetentionScreenState();
}

class _RetentionScreenState extends ConsumerState<RetentionScreen> {
  bool _backedUp = false;

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(repositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Data lebih dari 1 tahun'), actions: const [HelpButton(Help.retention)]),
      body: asyncView(ref.watch(expiredCyclesProvider), (list) {
        if (list.isEmpty) {
          return const EmptyState('Tidak ada siklus yang lebih dari 1 tahun.', icon: Icons.check_circle_outline);
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${list.length} siklus selesai lebih dari 1 tahun lalu. Supaya penyimpanan tetap ringan, '
              'siklus ini beserta seluruh isinya bisa dihapus. Backup dulu supaya datanya tetap kamu simpan.',
            ),
            const SizedBox(height: 12),
            for (final c in list) ListTile(dense: true, leading: const Icon(Icons.event), title: Text(cycleLabel(c))),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                if (await attempt(context, () => FileExchange.backup(repo))) setState(() => _backedUp = true);
              },
              icon: Icon(_backedUp ? Icons.check : Icons.backup_outlined),
              label: Text(_backedUp ? 'Sudah dibackup' : '1. Backup dulu'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: deficitColor),
              onPressed: !_backedUp
                  ? null
                  : () async {
                      final ok = await confirm(
                        context,
                        title: 'Hapus ${list.length} siklus?',
                        message: 'Siklus dan seluruh transaksinya dihapus permanen dari HP ini.',
                        confirmLabel: 'Hapus',
                        destructive: true,
                      );
                      if (ok && context.mounted) {
                        await attempt(context, () => repo.deleteCycles(list.map((c) => c.id).toList()));
                      }
                    },
              icon: const Icon(Icons.delete_outline),
              label: const Text('2. Hapus'),
            ),
          ],
        );
      }),
    );
  }
}
