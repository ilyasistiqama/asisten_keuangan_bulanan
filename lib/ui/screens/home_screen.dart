import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/summary.dart';
import '../../services/file_exchange.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../../app/theme.dart';
import '../actions.dart';
import '../common.dart';
import '../help.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeDataProvider);
    final master = ref.watch(masterDataProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: asyncView(home, (h) => asyncView(master, (m) => _HomeBody(home: h, master: m))),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.home, required this.master});
  final HomeData home;
  final MasterData master;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = home.summary;
    if (summary == null) {
      return EmptyState(
        'Belum ada siklus berjalan.\n\n'
        'Langkah pertama: tekan Gajian, isi gaji yang kamu terima, lalu bagi ke pos-pos anggaran '
        '(Makan, Bensin, Wifi, Tabungan, …). Setelah itu kamu tinggal mencatat setiap pengeluaran.',
        icon: Icons.payments_outlined,
        action: FilledButton.icon(
          onPressed: () => startPayday(context),
          icon: const Icon(Icons.payments),
          label: const Text('Gajian'),
        ),
      );
    }

    final sections = <Widget>[];
    for (final g in master.groups) {
      final list = summary.envelopes.where((e) => e.envelope.groupId == g.id).toList();
      if (list.isEmpty) continue;
      final total = list.fold(0, (a, e) => a + e.remaining);
      sections
        ..add(SectionHeader(g.name, trailing: Money(total, style: Theme.of(context).textTheme.labelLarge)))
        ..add(
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (final (i, e) in list.indexed) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  e.envelope.mode == EnvelopeMode.spending ? _SpendingTile(item: e) : _ChecklistTile(item: e),
                ],
              ],
            ),
          ),
        );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 56),
      children: [
        _Header(summary: summary),
        if (home.canUndoPayday) _UndoPaydayBanner(),
        if (home.needsBackup) const _BackupBanner(),
        if (home.expiredCycleCount > 0) _RetentionBanner(count: home.expiredCycleCount),
        _OverviewCard(summary: summary),
        const _QuickActions(),
        if (summary.reserve != 0) _ReserveCard(reserve: summary.reserve),
        ...sections,
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.summary});
  final CycleSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = daysElapsed(summary.cycle.startedAt, DateTime.now());
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gajian ${formatDateShort(summary.cycle.startedAt)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                Text('Hari ke-$days', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const HelpButton(Help.home),
        ],
      ),
    );
  }
}

/// Shows the payday info dialog first; nothing changes until the wizard's final step.
Future<void> startPayday(BuildContext context) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.payments_outlined),
      title: const Text('Mulai Gajian?'),
      content: const Text(
        'Kamu akan dipandu langkah demi langkah:\n'
        '1. Rekap siklus sekarang\n'
        '2. Tentukan nasib minus & sisa dana\n'
        '3. Isi gaji dan potongan\n'
        '4. Bagi alokasi baru\n\n'
        'Tidak ada data yang berubah sampai kamu menekan tombol konfirmasi di langkah terakhir.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Nanti')),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Mulai')),
      ],
    ),
  );
  if (go == true && context.mounted) context.push('/payday');
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.summary});
  final CycleSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spending = summary.envelopes.where((e) => e.envelope.mode == EnvelopeMode.spending);
    final spent = spending.fold(0, (a, e) => a + e.spent);
    final budget = spending.fold(0, (a, e) => a + e.budget);
    final remaining = spending.fold(0, (a, e) => a + e.remaining);
    final pace = computePace(start: summary.cycle.startedAt, now: DateTime.now(), spent: spent, remaining: remaining);
    final ratio = budget <= 0 ? 0.0 : (spent / budget).clamp(0.0, 1.0);
    const onHero = Colors.white;
    final dim = onHero.withValues(alpha: 0.8);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: brandGradient(theme.colorScheme),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Sisa uang pengeluaran', style: theme.textTheme.labelLarge?.copyWith(color: dim)),
              ),
              IconButton(
                tooltip: 'Apa ini?',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.info_outline_rounded, size: 20, color: dim),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Sisa uang pengeluaran'),
                    content: const Text(
                      'Total sisa semua pos mode Transaksi (Makan, Bensin, …). '
                      'Pos centang seperti tagihan tidak dihitung di sini.\n\n'
                      'Rata-rata per hari = terpakai ÷ hari sejak gajian. '
                      '"Cukup ±N hari" = sisa ÷ rata-rata itu.',
                    ),
                    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Oke'))],
                  ),
                ),
              ),
            ],
          ),
          // Shrinks big amounts on narrow screens instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiah(remaining),
              maxLines: 1,
              style: theme.textTheme.displaySmall?.copyWith(
                color: onHero,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: onHero,
              backgroundColor: onHero.withValues(alpha: 0.25),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            pace.dailyAverage == 0
                ? 'Terpakai ${rupiah(spent)} dari ${rupiah(budget)}'
                : '${rupiah(pace.dailyAverage)}/hari · cukup ±${pace.daysLeft} hari lagi',
            style: theme.textTheme.bodyMedium?.copyWith(color: dim),
          ),
        ],
      ),
    );
  }
}

class _ReserveCard extends ConsumerWidget {
  const _ReserveCard({required this.reserve});
  final int reserve;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      leading: const Icon(Icons.savings_outlined),
      title: const Text('Dana mengendap'),
      subtitle: Money(reserve, bold: true),
      trailing: PopupMenuButton<int>(
        icon: const Icon(Icons.more_vert),
        onSelected: (v) => v == 0 ? openUseReserveForm(context, ref) : openSendForm(context, ref),
        itemBuilder: (c) => const [
          PopupMenuItem(value: 0, child: Text('Masukkan ke pos')),
          PopupMenuItem(value: 1, child: Text('Kirim ke bank')),
        ],
      ),
    ),
  );
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in [
          _QuickAction(Icons.swap_horiz_rounded, 'Talangi', () => openTransferForm(context, ref)),
          _QuickAction(Icons.add_card_rounded, 'Dana masuk', () => openIncomeForm(context, ref)),
          _QuickAction(Icons.account_balance_outlined, 'Ke bank', () => openSendForm(context, ref)),
          _QuickAction(Icons.payments_outlined, 'Gajian', () => startPayday(context)),
        ])
          Expanded(child: a),
      ],
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _SpendingTile extends ConsumerWidget {
  const _SpendingTile({required this.item});
  final EnvelopeSummary item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ratio = item.budget <= 0 ? (item.spent > 0 ? 1.0 : 0.0) : (item.spent / item.budget).clamp(0.0, 1.0);
    return InkWell(
      onTap: () => context.push('/envelope/${item.envelope.id}'),
      onLongPress: () => openExpenseForm(context, ref, envelopeId: item.envelope.id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(item.envelope.name, style: theme.textTheme.titleSmall)),
                Money(item.remaining, bold: true),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: ratio, minHeight: 6, color: item.isDeficit ? deficitColor : null),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${rupiah(item.spent)} / ${rupiah(item.budget)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
                if (item.isDeficit)
                  GestureDetector(
                    onTap: () => openTransferForm(context, ref, toEnvelopeId: item.envelope.id),
                    child: Text(
                      'Talangi',
                      style: theme.textTheme.labelMedium?.copyWith(color: deficitColor, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistTile extends ConsumerWidget {
  const _ChecklistTile({required this.item});
  final EnvelopeSummary item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final amount = item.checked ? item.spent : item.budget;
    return ListTile(
      leading: Checkbox(
        value: item.checked,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        onChanged: (_) => toggleChecklist(context, ref, item),
      ),
      title: Text(
        item.envelope.name,
        style: theme.textTheme.titleSmall?.copyWith(
          decoration: item.checked ? TextDecoration.lineThrough : null,
          color: item.checked ? theme.colorScheme.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(item.checked ? 'Sudah dibayar' : 'Belum dibayar'),
      trailing: Money(amount),
      onTap: () => context.push('/envelope/${item.envelope.id}'),
    );
  }
}

class _UndoPaydayBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: ListTile(
      leading: const Icon(Icons.undo),
      title: const Text('Gajian baru saja dilakukan'),
      subtitle: const Text('Salah isi? Bisa dibatalkan selama belum ada catatan di siklus baru.'),
      trailing: TextButton(
        onPressed: () async {
          final ok = await confirm(
            context,
            title: 'Batalkan gajian?',
            message: 'Siklus baru dihapus dan siklus sebelumnya dibuka kembali seperti semula.',
            confirmLabel: 'Batalkan gajian',
            destructive: true,
          );
          if (ok && context.mounted) {
            await attempt(context, ref.read(repositoryProvider).undoPayday);
          }
        },
        child: const Text('Batalkan'),
      ),
    ),
  );
}

class _BackupBanner extends ConsumerWidget {
  const _BackupBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    color: Theme.of(context).colorScheme.tertiaryContainer,
    child: ListTile(
      leading: const Icon(Icons.backup_outlined),
      title: const Text('Sudah gajian, backup dulu yuk'),
      subtitle: const Text('Data hanya ada di HP ini.'),
      trailing: TextButton(
        onPressed: () => attempt(context, () => FileExchange.backup(ref.read(repositoryProvider))),
        child: const Text('Backup'),
      ),
    ),
  );
}

class _RetentionBanner extends StatelessWidget {
  const _RetentionBanner({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: ListTile(
      leading: const Icon(Icons.history_toggle_off),
      title: Text('Ada $count siklus lebih dari 1 tahun'),
      subtitle: const Text('Backup dulu, lalu hapus supaya penyimpanan tetap ringan.'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/settings/retention'),
    ),
  );
}
