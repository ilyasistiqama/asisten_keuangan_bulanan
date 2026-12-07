import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../actions.dart';
import '../common.dart';
import '../help.dart';
import '../labels.dart';

/// Current-cycle detail of one envelope: numbers, actions and its history.
class EnvelopeDetailScreen extends ConsumerWidget {
  const EnvelopeDetailScreen({super.key, required this.envelopeId});
  final int envelopeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeDataProvider);
    final master = ref.watch(masterDataProvider);
    return asyncView(home, (h) {
      return asyncView(master, (m) {
        final summary = h.summary;
        final item = summary?.find(envelopeId);
        final env = m.envelope(envelopeId);
        if (summary == null || item == null || env == null) {
          return Scaffold(appBar: AppBar(), body: const EmptyState('Pos tidak ada di siklus berjalan.'));
        }
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(title: Text(env.name), actions: const [HelpButton(Help.envelopeDetail)]),
          floatingActionButton: env.mode == EnvelopeMode.spending
              ? FloatingActionButton.extended(
                  onPressed: () => openExpenseForm(context, ref, envelopeId: envelopeId),
                  icon: const Icon(Icons.add),
                  label: const Text('Catat'),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sisa', style: theme.textTheme.labelLarge),
                      Money(item.remaining, style: theme.textTheme.headlineMedium, bold: true),
                      const Divider(height: 24),
                      _row('Alokasi awal', item.allocated),
                      _row('Dana masuk', item.incoming),
                      _row('Dana keluar', -item.outgoing),
                      _row('Anggaran setelah pindahan', item.budget),
                      _row('Terpakai', -item.spent),
                    ],
                  ),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (env.mode == EnvelopeMode.checklist)
                    FilledButton.tonalIcon(
                      onPressed: () => toggleChecklist(context, ref, item),
                      icon: Icon(item.checked ? Icons.check_box : Icons.check_box_outline_blank),
                      label: Text(item.checked ? 'Batalkan tanda bayar' : 'Tandai sudah dibayar'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => openTransferForm(context, ref, toEnvelopeId: envelopeId),
                    icon: const Icon(Icons.call_received),
                    label: const Text('Talangi pos ini'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => openTransferForm(context, ref, fromEnvelopeId: envelopeId),
                    icon: const Icon(Icons.call_made),
                    label: const Text('Pindahkan sisa'),
                  ),
                  if (env.mode == EnvelopeMode.spending)
                    OutlinedButton.icon(
                      onPressed: () => openAdjustBalance(context, ref, item),
                      icon: const Icon(Icons.tune),
                      label: const Text('Sesuaikan saldo'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => openSendForm(context, ref, fromEnvelopeId: envelopeId),
                    icon: const Icon(Icons.account_balance_outlined),
                    label: const Text('Kirim ke bank'),
                  ),
                ],
              ),
              const SectionHeader('Riwayat siklus ini'),
              Builder(
                builder: (context) {
                  final data = ref
                      .watch(envelopeHistoryProvider((cycleId: summary.cycle.id, envelopeId: envelopeId)))
                      .value;
                  if (data == null) return const SizedBox.shrink();
                  final (expenses, moves) = data;
                  final entries = <(DateTime, Widget)>[
                    for (final e in expenses)
                      (
                        e.date,
                        ListTile(
                          title: Text(e.note.isEmpty ? expenseKindLabel(e.kind) : e.note),
                          subtitle: Text(formatDate(e.date)),
                          trailing: Money(-e.amount),
                          onTap: e.kind == ExpenseKind.expense || e.kind == ExpenseKind.adjustment
                              ? () => openExpenseForm(context, ref, editing: e)
                              : null,
                        ),
                      ),
                    for (final x in moves)
                      (
                        x.date,
                        ListTile(
                          leading: const Icon(Icons.swap_horiz),
                          title: Text(movementLabel(x, m)),
                          subtitle: Text(formatDate(x.date)),
                          trailing: Money(x.toEnvelopeId == envelopeId ? x.amount : -x.amount),
                        ),
                      ),
                  ]..sort((a, b) => b.$1.compareTo(a.$1));
                  if (entries.isEmpty) return const EmptyState('Belum ada catatan.');
                  return Column(children: [for (final e in entries) e.$2]);
                },
              ),
            ],
          ),
        );
      });
    });
  }

  Widget _row(String label, int amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Money(amount),
      ],
    ),
  );
}
