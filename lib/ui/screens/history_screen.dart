import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../actions.dart';
import '../common.dart';
import '../help.dart';
import '../labels.dart';

typedef _Filter = ({int? cycleId, int? envelopeId, String text});

final _expenseSearchProvider = StreamProvider.family<List<Expense>, _Filter>((ref, f) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(
    repo,
    () => repo.searchExpenses(cycleId: f.cycleId, envelopeId: f.envelopeId, text: f.text, limit: 500),
  );
});

final _movementsProvider = StreamProvider.family<List<Movement>, int>((ref, cycleId) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, () => repo.movements(cycleId));
});

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// null = all cycles. Defaults to the active cycle once loaded.
  int? _cycleId;
  bool _cycleChosen = false;
  int? _envelopeId;
  String _text = '';
  bool _showMovements = false;

  @override
  Widget build(BuildContext context) {
    final cycles = ref.watch(cyclesProvider).value ?? const <Cycle>[];
    final master = ref.watch(masterDataProvider).value;
    if (!_cycleChosen && cycles.isNotEmpty) {
      _cycleId = cycles.firstWhere((c) => c.status == CycleStatus.active, orElse: () => cycles.first).id;
      _cycleChosen = true;
    }
    final cycle = cycles.where((c) => c.id == _cycleId).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat'), actions: const [HelpButton(Help.history)]),
      body: master == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: false, label: Text('Pengeluaran')),
                        ButtonSegment(value: true, label: Text('Pindahan dana')),
                      ],
                      selected: {_showMovements},
                      onSelectionChanged: (v) => setState(() => _showMovements = v.first),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      FilterPill(
                        icon: Icons.calendar_month_outlined,
                        label: cycle == null ? 'Semua siklus' : cycleLabel(cycle),
                        active: true,
                        onTap: () async {
                          final r = await pickFromSheet<int?>(
                            context,
                            title: 'Pilih siklus',
                            selected: _cycleId,
                            options: [(null, 'Semua siklus'), for (final c in cycles) (c.id, cycleLabel(c))],
                          );
                          if (r != null) setState(() => _cycleId = r.$1);
                        },
                      ),
                      const SizedBox(width: 8),
                      FilterPill(
                        icon: Icons.folder_outlined,
                        label: master.envelope(_envelopeId)?.name ?? 'Semua pos',
                        active: _envelopeId != null,
                        onTap: () async {
                          final r = await pickFromSheet<int?>(
                            context,
                            title: 'Pilih pos',
                            selected: _envelopeId,
                            options: [(null, 'Semua pos'), for (final e in master.envelopes) (e.id, e.name)],
                          );
                          if (r != null) setState(() => _envelopeId = r.$1);
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: !_showMovements
                      ? _ExpenseList(
                          filter: (cycleId: _cycleId, envelopeId: _envelopeId, text: _text),
                          master: master,
                          cycles: cycles,
                          onSearch: (t) => setState(() => _text = t),
                        )
                      : cycle == null
                      ? const EmptyState('Pilih satu siklus untuk melihat pindahan dana.')
                      : _MovementList(cycle: cycle, master: master, envelopeId: _envelopeId),
                ),
              ],
            ),
    );
  }
}

class _ExpenseList extends ConsumerWidget {
  const _ExpenseList({required this.filter, required this.master, required this.cycles, required this.onSearch});
  final _Filter filter;
  final MasterData master;
  final List<Cycle> cycles;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rows = ref.watch(_expenseSearchProvider(filter));
    final closed = {for (final c in cycles) c.id: c.status == CycleStatus.closed};
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Cari catatan, mis. "ngopi"',
              isDense: true,
            ),
            onChanged: onSearch,
          ),
        ),
        Expanded(
          child: asyncView(rows, (list) {
            if (list.isEmpty) return const EmptyState('Tidak ada transaksi.', icon: Icons.receipt_long_outlined);
            final total = list.fold(0, (a, e) => a + e.amount);

            // Group by day, keeping the list order (newest first).
            final days = <(DateTime, List<Expense>)>[];
            for (final e in list) {
              if (days.isEmpty || !isSameDay(days.last.$1, e.date)) days.add((e.date, []));
              days.last.$2.add(e);
            }

            return ListView(
              padding: const EdgeInsets.only(bottom: 56),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${list.length} transaksi',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                      _Amount(total, style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
                for (final (day, items) in days) ...[
                  SectionHeader(
                    formatDate(day),
                    trailing: _Amount(
                      items.fold(0, (a, e) => a + e.amount),
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (final e in items)
                          ListTile(
                            leading: IconBadge(switch (e.kind) {
                              ExpenseKind.checklist => Icons.task_alt_rounded,
                              ExpenseKind.adjustment => Icons.tune_rounded,
                              ExpenseKind.expense => Icons.shopping_bag_outlined,
                            }),
                            title: Text(
                              e.note.isEmpty ? expenseKindLabel(e.kind) : e.note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(master.envelope(e.envelopeId)?.name ?? ''),
                            trailing: _Amount(e.amount),
                            onTap: () {
                              if (closed[e.cycleId] ?? false) {
                                showMessage(context, 'Siklus ini sudah ditutup dan terkunci.');
                              } else if (e.kind == ExpenseKind.checklist) {
                                showMessage(context, 'Ubah tanda bayar dari Beranda.');
                              } else {
                                openExpenseForm(context, ref, editing: e);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _MovementList extends ConsumerWidget {
  const _MovementList({required this.cycle, required this.master, this.envelopeId});
  final Cycle cycle;
  final MasterData master;
  final int? envelopeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(_movementsProvider(cycle.id));
    return asyncView(rows, (all) {
      final list = envelopeId == null
          ? all
          : all.where((m) => m.fromEnvelopeId == envelopeId || m.toEnvelopeId == envelopeId).toList();
      if (list.isEmpty) return const EmptyState('Belum ada pindahan dana.', icon: Icons.swap_horiz_rounded);
      final open = cycle.status == CycleStatus.active;
      final theme = Theme.of(context);
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 56),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final m in list)
                  ListTile(
                    leading: IconBadge(
                      m.fromPayday ? Icons.payments_outlined : Icons.swap_horiz_rounded,
                      color: theme.colorScheme.tertiary,
                    ),
                    title: Text(movementLabel(m, master)),
                    subtitle: Text(formatDateTime(m.date)),
                    trailing: Text(rupiah(m.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                    onLongPress: open && !m.fromPayday
                        ? () async {
                            final ok = await confirm(
                              context,
                              title: 'Hapus pindahan dana?',
                              message: movementLabel(m, master),
                              confirmLabel: 'Hapus',
                              destructive: true,
                            );
                            if (ok && context.mounted) {
                              await attempt(context, () => ref.read(repositoryProvider).deleteMovement(m.id));
                            }
                          }
                        : null,
                  ),
              ],
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Tahan lama untuk menghapus pindahan yang salah.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
        ],
      );
    });
  }
}

/// Spent amount shown as "-Rp…" in the normal text colour (red is kept for deficits).
class _Amount extends StatelessWidget {
  const _Amount(this.amount, {this.style});
  final int amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    '-${rupiah(amount)}',
    style: (style ?? DefaultTextStyle.of(context).style).copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}
