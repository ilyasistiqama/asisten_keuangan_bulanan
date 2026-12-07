import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/summary.dart';
import '../../services/file_exchange.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../common.dart';
import '../help.dart';
import '../labels.dart';

class _CycleReport {
  _CycleReport(this.summary, this.salary);
  final CycleSummary summary;
  final List<SalaryItem> salary;

  Cycle get cycle => summary.cycle;
  int get deductions => salary.where((s) => s.type == SalaryItemType.deduction).fold(0, (a, s) => a + s.amount);
  int get additions => salary.where((s) => s.type == SalaryItemType.addition).fold(0, (a, s) => a + s.amount);
  int get netSalary => cycle.baseSalary - deductions + additions;

  /// Spending from envelopes in "spending" mode only.
  int get dailySpent =>
      summary.envelopes.where((e) => e.envelope.mode == EnvelopeMode.spending).fold(0, (a, e) => a + e.spent);
}

/// Newest first.
final _reportsProvider = StreamProvider<List<_CycleReport>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, () async {
    final cycles = await repo.cycles();
    return [for (final c in cycles) _CycleReport(await repo.summary(c.id), await repo.salaryItems(c.id))];
  });
});

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  int? _cycleId;

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(_reportsProvider);
    final master = ref.watch(masterDataProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: 'Export CSV',
            onSelected: (v) => attempt(
              context,
              () => FileExchange.exportCsv(
                ref.read(repositoryProvider),
                cycleId: v == 'cycle' ? _cycleId : null,
                fileName: v == 'cycle' ? 'transaksi-siklus' : 'transaksi-semua',
              ),
            ),
            itemBuilder: (c) => const [
              PopupMenuItem(value: 'cycle', child: Text('Export CSV siklus ini')),
              PopupMenuItem(value: 'all', child: Text('Export CSV semua siklus')),
            ],
          ),
          const HelpButton(Help.reports),
        ],
      ),
      body: asyncView(reports, (list) {
        if (list.isEmpty || master == null) return const EmptyState('Belum ada data.', icon: Icons.insights_outlined);
        final selected = list.where((r) => r.cycle.id == _cycleId).firstOrNull ?? list.first;
        _cycleId = selected.cycle.id;
        final groups = [
          for (final g in master.groups)
            (g, selected.summary.envelopes.where((e) => e.envelope.groupId == g.id).toList()),
        ].where((x) => x.$2.isNotEmpty);

        return ListView(
          padding: const EdgeInsets.only(bottom: 56),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: FilterPill(
                  icon: Icons.calendar_month_outlined,
                  label: cycleLabel(selected.cycle),
                  active: true,
                  onTap: () async {
                    final r = await pickFromSheet<int>(
                      context,
                      title: 'Pilih siklus',
                      selected: selected.cycle.id,
                      options: [for (final r in list) (r.cycle.id, cycleLabel(r.cycle))],
                    );
                    if (r != null) setState(() => _cycleId = r.$1);
                  },
                ),
              ),
            ),
            _SummaryCard(report: selected),
            const SectionHeader('Per pos'),
            for (final (i, (g, items)) in groups.indexed)
              Card(
                margin: EdgeInsets.fromLTRB(16, i == 0 ? 0 : 12, 16, 0),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.name,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      for (final e in items) _EnvelopeRow(item: e),
                    ],
                  ),
                ),
              ),
            if (list.length > 1) ...[
              const SectionHeader('Pengeluaran harian per siklus'),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: _TrendChart(reports: list.take(12).toList().reversed.toList()),
              ),
            ],
            const SectionHeader('Potongan gaji per tahun'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: _deductionsPerYear(list)),
            ),
          ],
        );
      }),
    );
  }

  List<Widget> _deductionsPerYear(List<_CycleReport> list) {
    final perYear = <int, int>{};
    for (final r in list) {
      perYear[r.cycle.startedAt.year] = (perYear[r.cycle.startedAt.year] ?? 0) + r.deductions;
    }
    final years = perYear.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final y in years) ListTile(title: Text('$y'), trailing: Money(-perYear[y]!, bold: true))];
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.report});
  final _CycleReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = report.summary;
    final active = report.cycle.status == CycleStatus.active;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    Widget stat(String label, int n) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: muted),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Money(n, bold: true, style: theme.textTheme.titleSmall),
          ),
        ],
      ),
    );
    Widget line(String l, int n, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(l, style: theme.textTheme.bodyMedium)),
          Money(n, bold: bold),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total terpakai',
                    style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: active ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    active ? 'Berjalan' : 'Selesai',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: active ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              rupiah(s.totalSpent),
              style: theme.textTheme.headlineMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                stat('Gaji diterima', report.netSalary),
                const SizedBox(width: 12),
                stat('Sisa pos', s.totalRemaining),
                const SizedBox(width: 12),
                stat('Mengendap', s.reserve),
              ],
            ),
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 12),
                title: Text('Rincian', style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
                children: [
                  line('Gaji pokok', report.cycle.baseSalary),
                  if (report.deductions > 0) line('Potongan', -report.deductions),
                  if (report.additions > 0) line('Tambahan', report.additions),
                  line('Gaji diterima', report.netSalary, bold: true),
                  const Divider(height: 20),
                  line('Total alokasi', s.totalAllocated),
                  line('Anggaran setelah pindahan', s.totalBudget),
                  line('Terpakai', -s.totalSpent),
                  line('Sisa pos', s.totalRemaining, bold: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnvelopeRow extends StatelessWidget {
  const _EnvelopeRow({required this.item});
  final EnvelopeSummary item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = item.budget <= 0 ? (item.spent > 0 ? 1.0 : 0.0) : (item.spent / item.budget).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.envelope.name, style: theme.textTheme.titleSmall)),
              Money(item.remaining, bold: true),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: ratio, minHeight: 6, color: item.isDeficit ? deficitColor : null),
          const SizedBox(height: 4),
          Text(
            'Terpakai ${rupiah(item.spent)} dari ${rupiah(item.budget)}',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.reports});

  /// Oldest first.
  final List<_CycleReport> reports;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final maxY = reports.fold(0, (a, r) => r.dailySpent > a ? r.dailySpent : a).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
      child: SizedBox(
        height: 200,
        child: BarChart(
          BarChartData(
            maxY: maxY == 0 ? 1 : maxY * 1.15,
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                  rupiah(rod.toY.round()),
                  const TextStyle(color: Color(0xFFFFFFFF), fontWeight: FontWeight.w600),
                ),
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  getTitlesWidget: (v, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(rupiahShort(v.round()), style: const TextStyle(fontSize: 10)),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, meta) {
                    final i = v.toInt();
                    if (i < 0 || i >= reports.length) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(formatMonthYear(reports[i].cycle.startedAt), style: const TextStyle(fontSize: 10)),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < reports.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: reports[i].dailySpent.toDouble(),
                      color: color,
                      width: 16,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
