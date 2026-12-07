import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/repository.dart';
import '../../domain/payday.dart';
import '../../domain/summary.dart';
import '../../services/file_exchange.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../common.dart';
import '../help.dart';

enum _Step { recap, deficits, leftover, salary, allocation, confirm }

class _SalaryRow {
  _SalaryRow([String name = '', int? amount])
    : name = TextEditingController(text: name),
      amount = amountController(amount);
  final TextEditingController name;
  final TextEditingController amount;
}

class _SplitRow {
  _SplitRow();
  int? target;
  final amount = TextEditingController();
}

/// Step-by-step payday. Nothing is written until the final confirmation.
class PaydayScreen extends ConsumerStatefulWidget {
  const PaydayScreen({super.key});

  @override
  ConsumerState<PaydayScreen> createState() => _PaydayScreenState();
}

class _PaydayScreenState extends ConsumerState<PaydayScreen> {
  CycleSummary? _old;
  MasterData? _master;
  bool _loading = true;

  final _baseSalary = TextEditingController();
  final _deductions = <_SalaryRow>[];
  final _additions = <_SalaryRow>[];
  List<String> _deductionNames = [];
  List<String> _additionNames = [];
  final _deficitHandling = <int, DeficitHandling>{};
  final _toEnvelopes = <_SplitRow>[];
  final _toDestinations = <_SplitRow>[];
  final _allocations = <int, TextEditingController>{};

  late List<_Step> _steps;
  int _index = 0;
  bool _reviewed = false;
  bool _saving = false;

  Repository get repo => ref.read(repositoryProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await repo.activeCycle();
    final master = MasterData(
      groups: await repo.groups(),
      envelopes: await repo.envelopes(),
      destinations: await repo.destinations(),
    );
    final old = active == null ? null : await repo.summary(active.id);
    _baseSalary.text = number(await repo.baseSalary());
    _deductionNames = await repo.rememberedNames(SettingKey.deductionNames);
    _additionNames = await repo.rememberedNames(SettingKey.additionNames);
    for (final e in master.activeEnvelopes) {
      _allocations[e.id] = amountController(e.planned)..addListener(_refresh);
    }
    _baseSalary.addListener(_refresh);
    setState(() {
      _old = old;
      _master = master;
      _steps = [
        if (old != null) _Step.recap,
        if (old != null && old.deficits.isNotEmpty) _Step.deficits,
        if (old != null && old.distributableLeftover > 0) _Step.leftover,
        _Step.salary,
        _Step.allocation,
        _Step.confirm,
      ];
      _loading = false;
    });
  }

  void _refresh() => setState(() {});

  CycleSummary get _oldOrEmpty =>
      _old ??
      CycleSummary(
        cycle: Cycle(
          id: -1,
          startedAt: DateTime.now(),
          status: CycleStatus.active,
          baseSalary: 0,
          reserveIn: 0,
          deficitFromSalary: 0,
        ),
        envelopes: const [],
        reserve: 0,
      );

  List<SalaryLine> _lines(List<_SalaryRow> rows) => [
    for (final r in rows)
      if ((parseAmount(r.amount.text) ?? 0) > 0)
        SalaryLine(r.name.text.trim().isEmpty ? 'Lainnya' : r.name.text.trim(), parseAmount(r.amount.text)!),
  ];

  Map<int, int> _split(List<_SplitRow> rows) {
    final m = <int, int>{};
    for (final r in rows) {
      final n = parseAmount(r.amount.text) ?? 0;
      if (r.target == null || n <= 0) continue;
      m[r.target!] = (m[r.target!] ?? 0) + n;
    }
    return m;
  }

  PaydayPlan get _plan => PaydayPlan(
    baseSalary: parseAmount(_baseSalary.text) ?? 0,
    deductions: _lines(_deductions),
    additions: _lines(_additions),
    deficitHandling: Map.of(_deficitHandling),
    leftoverToEnvelopes: _split(_toEnvelopes),
    leftoverToDestinations: _split(_toDestinations),
    allocations: {for (final e in _allocations.entries) e.key: parseAmount(e.value.text) ?? 0},
  );

  PaydayEvaluation get _eval => evaluatePayday(_oldOrEmpty, _plan);

  /// Message blocking the current step, or null when it may proceed.
  String? _blocker(_Step step, PaydayEvaluation ev) => switch (step) {
    _Step.deficits =>
      _old!.deficits.every((d) => _deficitHandling.containsKey(d.envelope.id))
          ? (ev.distributable < 0 ? 'Sisa tidak cukup untuk menutup minus "dari sisa".' : null)
          : 'Pilih cara menutup setiap minus.',
    _Step.leftover =>
      ev.toEnvelopes + ev.toDestinations > ev.distributable ? 'Pembagian melebihi sisa yang tersedia.' : null,
    _Step.salary => ev.netSalary <= 0 ? 'Gaji diterima harus lebih dari 0.' : null,
    _Step.allocation => ev.unallocated < 0 ? 'Total alokasi melebihi dana tersedia.' : null,
    _ => null,
  };

  Future<void> _finish() async {
    final ok = await confirm(
      context,
      title: 'Tutup siklus & mulai yang baru?',
      message: 'Siklus sekarang akan dikunci. Masih bisa dibatalkan dari Beranda selama siklus baru belum ada catatan.',
      confirmLabel: 'Ya, mulai siklus baru',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    final done = await attempt(context, () => repo.payday(_plan));
    if (!mounted) return;
    setState(() => _saving = false);
    if (!done) return;
    final backup = await confirm(
      context,
      title: 'Gajian tercatat 🎉',
      message: 'Backup data sekarang? Simpan file-nya ke Google Drive atau kirim ke chat sendiri.',
      confirmLabel: 'Backup sekarang',
    );
    if (backup && mounted) await attempt(context, () => FileExchange.backup(repo));
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final ev = _eval;
    final step = _steps[_index];
    final blocker = _blocker(step, ev);
    final last = _index == _steps.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text('Gajian · ${_index + 1}/${_steps.length}'),
        actions: [HelpButton(Help.paydaySteps[step.index])],
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () async {
            if (await confirm(context, title: 'Keluar dari gajian?', message: 'Isian di wizard ini tidak disimpan.') &&
                context.mounted) {
              context.pop();
            }
          },
        ),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: _body(step, ev)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (blocker != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(blocker, style: const TextStyle(color: deficitColor)),
                ),
              Row(
                children: [
                  if (_index > 0)
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _index--;
                        _reviewed = false;
                      }),
                      child: const Text('Kembali'),
                    ),
                  const Spacer(),
                  if (!last)
                    FilledButton(
                      onPressed: blocker == null ? () => setState(() => _index++) : null,
                      child: const Text('Lanjut'),
                    )
                  else
                    FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                      onPressed: ev.isValid && _reviewed && !_saving ? _finish : null,
                      child: const Text('Tutup siklus & mulai baru'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(_Step step, PaydayEvaluation ev) => switch (step) {
    _Step.recap => _recap(),
    _Step.deficits => _deficitStep(ev),
    _Step.leftover => _leftoverStep(ev),
    _Step.salary => _salaryStep(ev),
    _Step.allocation => _allocationStep(ev),
    _Step.confirm => _confirmStep(ev),
  };

  Widget _title(String text, [String? subtitle]) => SheetTitle(text, subtitle: subtitle);

  Widget _line(String label, int amount, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: bold ? const TextStyle(fontWeight: FontWeight.w600) : null),
        ),
        Money(amount, bold: bold),
      ],
    ),
  );

  // ── Step 1: recap ──
  List<Widget> _recap() {
    final old = _old!;
    final master = _master!;
    return [
      _title('Rekap siklus sekarang', 'Sejak ${formatDate(old.cycle.startedAt)}'),
      for (final g in master.groups)
        if (old.envelopes.any((e) => e.envelope.groupId == g.id)) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(g.name, style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final e in old.envelopes.where((e) => e.envelope.groupId == g.id))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(e.envelope.name),
              subtitle: Text('Anggaran ${rupiah(e.budget)} · terpakai ${rupiah(e.spent)}'),
              trailing: Money(e.remaining, bold: true),
            ),
        ],
      const Divider(height: 32),
      _line('Total anggaran', old.totalBudget),
      _line('Total terpakai', old.totalSpent),
      _line('Total sisa pos', old.totalRemaining, bold: true),
      _line('Dana mengendap', old.reserve),
    ];
  }

  // ── Step 2: deficits ──
  List<Widget> _deficitStep(PaydayEvaluation ev) => [
    _title('Pos yang minus', 'Tentukan dari mana setiap minus ditutup.'),
    for (final d in _old!.deficits)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(d.envelope.name)),
                  Money(d.remaining, bold: true),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final (h, label) in [
                    (DeficitHandling.fromSalary, 'Potong dari gaji baru'),
                    if (!d.envelope.archived) (DeficitHandling.fromSameEnvelope, 'Potong pos ini bulan depan'),
                    (DeficitHandling.fromLeftover, 'Tutup dari sisa'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _deficitHandling[d.envelope.id] == h,
                      onSelected: (_) => setState(() => _deficitHandling[d.envelope.id] = h),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    const SizedBox(height: 12),
    _line('Ditutup dari gaji baru', ev.deficitFromSalary),
    _line('Ditutup dari pos yang sama', ev.deficitFromEnvelopes),
    _line('Ditutup dari sisa', ev.deficitFromLeftover),
  ];

  // ── Step 3: leftover ──
  List<Widget> _leftoverStep(PaydayEvaluation ev) {
    final master = _master!;
    Widget row(_SplitRow r, List<_SplitRow> list, Widget picker) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: picker),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: AmountField(controller: r.amount, onChanged: (_) => _refresh()),
          ),
          IconButton(onPressed: () => setState(() => list.remove(r)), icon: const Icon(Icons.close)),
        ],
      ),
    );
    return [
      _title(
        'Sisa dana siklus ini',
        'Sisa ${rupiah(ev.distributable)} mau diapakan? Yang tidak dibagi akan mengendap.',
      ),
      Text('Ke pos siklus baru', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      for (final r in _toEnvelopes)
        row(
          r,
          _toEnvelopes,
          EnvelopePicker(master: master, value: r.target, label: 'Pos', onChanged: (v) => setState(() => r.target = v)),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => setState(() => _toEnvelopes.add(_SplitRow())),
          icon: const Icon(Icons.add),
          label: const Text('Tambah ke pos'),
        ),
      ),
      const SizedBox(height: 12),
      Text('Transfer ke bank / e-wallet', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      for (final r in _toDestinations)
        row(
          r,
          _toDestinations,
          DropdownButtonFormField<int>(
            initialValue: r.target,
            isExpanded: true,
            items: [for (final d in master.activeDestinations) DropdownMenuItem(value: d.id, child: Text(d.name))],
            onChanged: (v) => setState(() => r.target = v),
            decoration: const InputDecoration(labelText: 'Tujuan'),
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: master.activeDestinations.isEmpty ? null : () => setState(() => _toDestinations.add(_SplitRow())),
          icon: const Icon(Icons.add),
          label: Text(master.activeDestinations.isEmpty ? 'Tambahkan tujuan di Pengaturan dulu' : 'Tambah transfer'),
        ),
      ),
      const Divider(height: 32),
      _line('Sisa tersedia', ev.distributable),
      _line('Ke pos', -ev.toEnvelopes),
      _line('Ke bank / e-wallet', -ev.toDestinations),
      _line('Dibiarkan mengendap', ev.distributable - ev.toEnvelopes - ev.toDestinations, bold: true),
    ];
  }

  // ── Step 4: salary ──
  List<Widget> _salaryStep(PaydayEvaluation ev) {
    Widget rows(String title, List<_SalaryRow> list, List<String> names, String addLabel) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        for (final r in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: r.name,
                    decoration: const InputDecoration(labelText: 'Keterangan'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: AmountField(controller: r.amount, onChanged: (_) => _refresh()),
                ),
                IconButton(onPressed: () => setState(() => list.remove(r)), icon: const Icon(Icons.close)),
              ],
            ),
          ),
        Wrap(
          spacing: 8,
          children: [
            for (final n in names) ActionChip(label: Text(n), onPressed: () => setState(() => list.add(_SalaryRow(n)))),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: Text(addLabel),
              onPressed: () => setState(() => list.add(_SalaryRow())),
            ),
          ],
        ),
      ],
    );

    return [
      _title('Gaji bulan ini', 'Isi potongan (mis. denda telat) dan tambahan (bonus/lembur) kalau ada.'),
      AmountField(controller: _baseSalary, label: 'Gaji pokok', validator: (n) => null),
      const SizedBox(height: 20),
      rows('Potongan', _deductions, _deductionNames, 'Potongan lain'),
      const SizedBox(height: 20),
      rows('Tambahan', _additions, _additionNames, 'Tambahan lain'),
      const Divider(height: 32),
      _line('Gaji diterima', ev.netSalary, bold: true),
      if (ev.deficitFromSalary > 0) _line('Minus siklus lalu dipotong dari gaji', -ev.deficitFromSalary),
      _line('Dana untuk dialokasikan', ev.allocationLimit, bold: true),
    ];
  }

  // ── Step 5: allocation ──
  List<Widget> _allocationStep(PaydayEvaluation ev) {
    final master = _master!;
    return [
      _title('Alokasi siklus baru', 'Terisi dari rencana alokasi. Ubah seperlunya.'),
      _AllocationStatus(ev: ev),
      for (final (g, list) in master.envelopesByGroup()) ...[
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(g.name, style: Theme.of(context).textTheme.titleSmall),
        ),
        for (final e in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AmountField(controller: _allocations[e.id]!, label: e.name, validator: (n) => null),
          ),
      ],
    ];
  }

  // ── Step 6: confirm ──
  List<Widget> _confirmStep(PaydayEvaluation ev) {
    final master = _master!;
    final plan = _plan;
    return [
      _title('Cek sekali lagi', 'Setelah dikonfirmasi, siklus sekarang dikunci.'),
      if (_old != null) ...[
        _line('Sisa siklus lama', ev.leftover),
        if (ev.deficitFromLeftover > 0) _line('Dipakai menutup minus', -ev.deficitFromLeftover),
        for (final e in plan.leftoverToEnvelopes.entries) _line('Ke ${master.envelope(e.key)?.name}', -e.value),
        for (final e in plan.leftoverToDestinations.entries) _line('Ke ${master.destination(e.key)?.name}', -e.value),
        _line('Mengendap', ev.newReserve, bold: true),
        const Divider(height: 24),
      ],
      _line('Gaji pokok', plan.baseSalary),
      for (final d in plan.deductions) _line(d.name, -d.amount),
      for (final a in plan.additions) _line(a.name, a.amount),
      _line('Gaji diterima', ev.netSalary, bold: true),
      if (ev.deficitFromSalary > 0) _line('Minus dipotong dari gaji', -ev.deficitFromSalary),
      _line('Total alokasi', ev.totalAllocated),
      _line('Belum dialokasikan', ev.unallocated, bold: true),
      if (ev.unallocated > 0)
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Text('Dana yang belum dialokasikan tidak masuk pos mana pun.'),
        ),
      for (final err in ev.errors)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('• $err', style: const TextStyle(color: deficitColor)),
        ),
      const SizedBox(height: 16),
      CheckboxListTile(
        value: _reviewed,
        onChanged: (v) => setState(() => _reviewed = v ?? false),
        title: const Text('Saya sudah cek semuanya'),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
    ];
  }
}

class _AllocationStatus extends StatelessWidget {
  const _AllocationStatus({required this.ev});
  final PaydayEvaluation ev;

  @override
  Widget build(BuildContext context) {
    final over = ev.unallocated < 0;
    return Card(
      color: over ? const Color(0xFFFFEBEE) : Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _r('Dana tersedia', ev.allocationLimit),
            _r('Teralokasi', ev.totalAllocated),
            _r(over ? 'Kelebihan' : 'Belum dialokasikan', ev.unallocated),
          ],
        ),
      ),
    );
  }

  Widget _r(String l, int n) => Row(
    children: [
      Expanded(child: Text(l)),
      Money(n, bold: true),
    ],
  );
}
