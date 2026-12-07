import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../state/providers.dart';
import '../common.dart';
import '../help.dart';

/// Outside destinations for leftover money (banks, e-wallets).
class DestinationsScreen extends ConsumerWidget {
  const DestinationsScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, [Destination? d]) async {
    final controller = TextEditingController(text: d?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(d == null ? 'Tujuan baru' : 'Ganti nama tujuan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama', hintText: 'mis. Bank Jago, DANA, ShopeePay'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text.trim()), child: const Text('Simpan')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final repo = ref.read(repositoryProvider);
    if (d == null) {
      await repo.addDestination(name);
    } else {
      await repo.updateDestination(d.id, name: name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final master = ref.watch(masterDataProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tujuan transfer'), actions: const [HelpButton(Help.destinations)]),
      floatingActionButton: FloatingActionButton(onPressed: () => _edit(context, ref), child: const Icon(Icons.add)),
      body: asyncView(master, (m) {
        if (m.destinations.isEmpty) {
          return const EmptyState('Belum ada tujuan. Tambahkan bank atau e-wallet tempat menyimpan sisa dana.');
        }
        return ListView(
          children: [
            for (final d in m.destinations)
              ListTile(
                leading: const Icon(Icons.account_balance_outlined),
                title: Text(d.name, style: d.archived ? const TextStyle(decoration: TextDecoration.lineThrough) : null),
                subtitle: d.archived ? const Text('Diarsipkan') : null,
                onTap: () => _edit(context, ref, d),
                trailing: IconButton(
                  tooltip: d.archived ? 'Aktifkan lagi' : 'Arsipkan',
                  icon: Icon(d.archived ? Icons.unarchive_outlined : Icons.archive_outlined),
                  onPressed: () => ref.read(repositoryProvider).updateDestination(d.id, archived: !d.archived),
                ),
              ),
          ],
        );
      }),
    );
  }
}
