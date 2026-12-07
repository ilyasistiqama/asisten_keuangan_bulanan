import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../state/providers.dart';
import '../common.dart';
import '../help.dart';
import '../labels.dart';

/// Manage envelope groups and envelopes.
class EnvelopesScreen extends ConsumerStatefulWidget {
  const EnvelopesScreen({super.key});

  @override
  ConsumerState<EnvelopesScreen> createState() => _EnvelopesScreenState();
}

class _EnvelopesScreenState extends ConsumerState<EnvelopesScreen> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final master = ref.watch(masterDataProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelompok & pos'),
        actions: [
          const HelpButton(Help.envelopes),
          IconButton(
            tooltip: _showArchived ? 'Sembunyikan arsip' : 'Tampilkan arsip',
            icon: Icon(_showArchived ? Icons.inventory_2 : Icons.inventory_2_outlined),
            onPressed: () => setState(() => _showArchived = !_showArchived),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addMenu(context, master.value),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: asyncView(master, (m) {
        final groups = m.groups.where((g) => _showArchived || !g.archived).toList();
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                'Perubahan di sini tidak mengubah alokasi siklus berjalan. '
                'Pos yang diarsipkan tidak muncul lagi, tapi riwayatnya tetap ada.',
              ),
            ),
            for (var gi = 0; gi < groups.length; gi++) ...[
              _GroupHeader(group: groups[gi], master: m, index: gi, count: groups.length),
              for (final e in _envelopesOf(m, groups[gi]))
                ListTile(
                  title: Text(
                    e.name,
                    style: e.archived ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                  ),
                  subtitle: Text(envelopeModeLabel(e.mode)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.arrow_upward), onPressed: () => _moveEnvelope(m, e, -1)),
                      IconButton(icon: const Icon(Icons.arrow_downward), onPressed: () => _moveEnvelope(m, e, 1)),
                    ],
                  ),
                  onTap: () => _editEnvelope(context, m, e),
                ),
            ],
          ],
        );
      }),
    );
  }

  List<Envelope> _envelopesOf(MasterData m, EnvelopeGroup g) =>
      m.envelopes.where((e) => e.groupId == g.id && (_showArchived || !e.archived)).toList();

  /// Swaps an envelope with its neighbour inside the same group.
  Future<void> _moveEnvelope(MasterData m, Envelope e, int delta) async {
    final list = m.envelopes.where((x) => x.groupId == e.groupId).toList();
    final i = list.indexWhere((x) => x.id == e.id);
    final j = i + delta;
    if (j < 0 || j >= list.length) return;
    final ids = m.envelopes.map((x) => x.id).toList();
    final a = ids.indexOf(list[i].id), b = ids.indexOf(list[j].id);
    ids[a] = list[j].id;
    ids[b] = list[i].id;
    await ref.read(repositoryProvider).reorderEnvelopes(ids);
  }

  Future<void> _addMenu(BuildContext context, MasterData? m) async {
    if (m == null) return;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.label_outline),
              title: const Text('Pos anggaran baru'),
              onTap: () => Navigator.pop(c, 'envelope'),
            ),
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('Kelompok baru'),
              onTap: () => Navigator.pop(c, 'group'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'group') {
      final name = await _askName(context, 'Kelompok baru');
      if (name != null) await ref.read(repositoryProvider).addGroup(name);
    } else if (choice == 'envelope') {
      await _editEnvelope(context, m, null);
    }
  }

  Future<void> _editEnvelope(BuildContext context, MasterData m, Envelope? e) async {
    if (m.activeGroups.isEmpty) {
      showMessage(context, 'Buat kelompok dulu.');
      return;
    }
    await showFormSheet(context, (c) => _EnvelopeForm(master: m, envelope: e));
  }
}

class _GroupHeader extends ConsumerWidget {
  const _GroupHeader({required this.group, required this.master, required this.index, required this.count});
  final EnvelopeGroup group;
  final MasterData master;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(repositoryProvider);
    return SectionHeader(
      group.archived ? '${group.name} (arsip)' : group.name,
      trailing: PopupMenuButton<String>(
        onSelected: (v) async {
          final ids = master.groups.map((g) => g.id).toList();
          switch (v) {
            case 'rename':
              final name = await _askName(context, 'Ganti nama kelompok', initial: group.name);
              if (name != null) await repo.updateGroup(group.id, name: name);
            case 'up' || 'down':
              final i = ids.indexOf(group.id);
              final j = v == 'up' ? i - 1 : i + 1;
              if (j < 0 || j >= ids.length) return;
              ids[i] = ids[j];
              ids[j] = group.id;
              await repo.reorderGroups(ids);
            case 'archive':
              final active = master.envelopes.where((e) => e.groupId == group.id && !e.archived);
              if (!group.archived && active.isNotEmpty) {
                showMessage(context, 'Pindahkan atau arsipkan dulu pos di kelompok ini.');
                return;
              }
              await repo.updateGroup(group.id, archived: !group.archived);
          }
        },
        itemBuilder: (c) => [
          const PopupMenuItem(value: 'rename', child: Text('Ganti nama')),
          if (index > 0) const PopupMenuItem(value: 'up', child: Text('Naikkan')),
          if (index < count - 1) const PopupMenuItem(value: 'down', child: Text('Turunkan')),
          PopupMenuItem(value: 'archive', child: Text(group.archived ? 'Aktifkan lagi' : 'Arsipkan')),
        ],
      ),
    );
  }
}

Future<String?> _askName(BuildContext context, String title, {String initial = ''}) async {
  final controller = TextEditingController(text: initial);
  final r = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Nama'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(c, controller.text.trim()), child: const Text('Simpan')),
      ],
    ),
  );
  return (r == null || r.isEmpty) ? null : r;
}

class _EnvelopeForm extends ConsumerStatefulWidget {
  const _EnvelopeForm({required this.master, this.envelope});
  final MasterData master;
  final Envelope? envelope;

  @override
  ConsumerState<_EnvelopeForm> createState() => _EnvelopeFormState();
}

class _EnvelopeFormState extends ConsumerState<_EnvelopeForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.envelope?.name ?? '');
  late int? _groupId = widget.envelope?.groupId ?? widget.master.activeGroups.first.id;
  late EnvelopeMode _mode = widget.envelope?.mode ?? EnvelopeMode.spending;

  @override
  Widget build(BuildContext context) {
    final e = widget.envelope;
    final repo = ref.read(repositoryProvider);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(e == null ? 'Pos baru' : 'Ubah pos'),
          TextFormField(
            controller: _name,
            autofocus: e == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nama pos'),
            validator: (s) => (s ?? '').trim().isEmpty ? 'Isi nama' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _groupId,
            decoration: const InputDecoration(labelText: 'Kelompok'),
            items: [
              for (final g in widget.master.groups.where((g) => !g.archived || g.id == _groupId))
                DropdownMenuItem(value: g.id, child: Text(g.name)),
            ],
            onChanged: (v) => setState(() => _groupId = v),
          ),
          const SizedBox(height: 16),
          Text('Cara pakai', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<EnvelopeMode>(
            segments: const [
              ButtonSegment(value: EnvelopeMode.spending, label: Text('Per pengeluaran')),
              ButtonSegment(value: EnvelopeMode.checklist, label: Text('Dicentang')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 4),
          Text(envelopeModeLabel(_mode), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          Row(
            children: [
              if (e != null)
                TextButton.icon(
                  onPressed: () async {
                    if (!e.archived) {
                      final ok = await confirm(
                        context,
                        title: 'Arsipkan "${e.name}"?',
                        message:
                            'Pos tidak muncul lagi di gajian berikutnya. Alokasinya bisa kamu pindahkan '
                            'ke pos lain saat gajian. Riwayatnya tetap tersimpan.',
                        confirmLabel: 'Arsipkan',
                      );
                      if (!ok) return;
                      await repo.updateEnvelope(e.id, archived: true, planned: 0);
                    } else {
                      await repo.updateEnvelope(e.id, archived: false);
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: Icon(e.archived ? Icons.unarchive_outlined : Icons.archive_outlined),
                  label: Text(e.archived ? 'Aktifkan lagi' : 'Arsipkan'),
                ),
              const Spacer(),
              FilledButton(
                onPressed: () async {
                  if (!_form.currentState!.validate()) return;
                  final ok = await attempt(context, () async {
                    if (e == null) {
                      await repo.addEnvelope(groupId: _groupId!, name: _name.text, mode: _mode);
                    } else {
                      await repo.updateEnvelope(e.id, name: _name.text, groupId: _groupId, mode: _mode);
                    }
                  });
                  if (ok && context.mounted) Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
