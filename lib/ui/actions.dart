import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/repository.dart';
import '../domain/summary.dart';
import '../state/providers.dart';
import '../util/format.dart';
import 'common.dart';
import 'help.dart';

// ═════════════════════════ Record expense ═════════════════════════

/// Opens the add/edit expense form. After a single save the sheet closes and
/// a snackbar offers to undo.
Future<void> openExpenseForm(BuildContext context, WidgetRef ref, {Expense? editing, int? envelopeId}) async {
  final master = ref.read(masterDataProvider).value;
  final summary = ref.read(homeDataProvider).value?.summary;
  if (master == null) return;
  if (summary == null && editing == null) {
    showMessage(context, 'Belum ada siklus berjalan. Tekan Gajian dulu.');
    return;
  }
  final saved = await showFormSheet<Expense>(
    context,
    (c) => ExpenseForm(master: master, editing: editing, envelopeId: envelopeId, cycleStart: summary?.cycle.startedAt),
  );
  if (saved != null && context.mounted) {
    final repo = ref.read(repositoryProvider);
    showMessage(
      context,
      'Tersimpan: ${master.envelope(saved.envelopeId)?.name} −${rupiah(saved.amount)}',
      action: SnackBarAction(label: 'Urungkan', onPressed: () => repo.deleteExpense(saved.id)),
    );
  }
}

class ExpenseForm extends ConsumerStatefulWidget {
  const ExpenseForm({super.key, required this.master, this.editing, this.envelopeId, this.cycleStart});

  final MasterData master;
  final Expense? editing;
  final int? envelopeId;
  final DateTime? cycleStart;

  @override
  ConsumerState<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends ConsumerState<ExpenseForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _note;
  int? _envelopeId;
  late DateTime _date;
  List<int> _quick = [];
  List<({String note, int envelopeId})> _suggestions = [];
  String? _lastSavedLabel;
  int? _lastSavedId;
  bool _busy = false;

  Repository get repo => ref.read(repositoryProvider);
  bool get _isEdit => widget.editing != null;

  bool _selectable(Envelope? e) => e != null && !e.archived && e.mode == EnvelopeMode.spending;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _amount = amountController(e?.amount);
    _note = TextEditingController(text: e?.note ?? '');
    _date = e?.date ?? DateTime.now();
    _envelopeId = e?.envelopeId ?? widget.envelopeId;
    if (_envelopeId == null) {
      repo.lastEnvelope().then((id) {
        if (mounted && _envelopeId == null && _selectable(widget.master.envelope(id))) _selectEnvelope(id);
      });
    } else {
      _loadQuickAmounts();
    }
    _loadSuggestions();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _selectEnvelope(int? id) {
    setState(() => _envelopeId = id);
    _loadQuickAmounts();
  }

  Future<void> _loadQuickAmounts() async {
    final id = _envelopeId;
    if (id == null) return;
    final q = await repo.quickAmounts(id);
    if (mounted && id == _envelopeId) setState(() => _quick = q);
  }

  Future<void> _loadSuggestions() async {
    final s = await repo.noteSuggestions(_note.text);
    if (mounted) setState(() => _suggestions = s.where((x) => x.note != _note.text).take(6).toList());
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = widget.cycleStart ?? now.subtract(const Duration(days: 60));
    final d = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(first) ? first : _date,
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: now,
      helpText: 'Tanggal pengeluaran',
    );
    if (d != null) setState(() => _date = d);
  }

  /// Today → current time; unchanged date while editing → keep original time; else noon.
  DateTime get _dateToSave {
    final now = DateTime.now();
    if (isSameDay(_date, now)) return now;
    if (_isEdit && isSameDay(_date, widget.editing!.date)) return widget.editing!.date;
    return DateTime(_date.year, _date.month, _date.day, 12);
  }

  Future<void> _save({required bool addAnother}) async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final amount = parseAmount(_amount.text)!;
    final envelopeId = _envelopeId!;
    try {
      if (_isEdit) {
        await repo.updateExpense(
          widget.editing!.id,
          envelopeId: envelopeId,
          date: _dateToSave,
          amount: amount,
          note: _note.text,
        );
        if (mounted) Navigator.pop(context);
        return;
      }
      final id = await repo.addExpense(envelopeId: envelopeId, date: _dateToSave, amount: amount, note: _note.text);
      if (!mounted) return;
      await offerDeficitCover(context, ref, envelopeId);
      if (!mounted) return;
      if (addAnother) {
        _amount.clear();
        _note.clear();
        setState(() {
          _lastSavedLabel = '${widget.master.envelope(envelopeId)?.name} −${rupiah(amount)}';
          _lastSavedId = id;
        });
        _loadQuickAmounts();
        _loadSuggestions();
      } else {
        final saved = await repo.expense(id);
        if (mounted) Navigator.pop(context, saved);
      }
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Hapus transaksi?',
      message: 'Transaksi ini akan dihapus dan sisa pos dihitung ulang.',
      confirmLabel: 'Hapus',
      destructive: true,
    );
    if (!ok || !mounted) return;
    if (await attempt(context, () => repo.deleteExpense(widget.editing!.id)) && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(homeDataProvider).value?.summary;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(_isEdit ? 'Ubah pengeluaran' : 'Catat pengeluaran', help: Help.expense),
          if (_lastSavedLabel != null)
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.check_circle_outline),
                title: Text('Tersimpan: $_lastSavedLabel'),
                trailing: TextButton(
                  onPressed: () async {
                    final id = _lastSavedId;
                    if (id == null) return;
                    await repo.deleteExpense(id);
                    setState(() {
                      _lastSavedLabel = null;
                      _lastSavedId = null;
                    });
                  },
                  child: const Text('Urungkan'),
                ),
              ),
            ),
          const SizedBox(height: 8),
          EnvelopePicker(
            master: widget.master,
            value: _envelopeId,
            where: (e) => e.mode == EnvelopeMode.spending || e.id == widget.editing?.envelopeId,
            trailing: (e) {
              final s = summary?.find(e.id);
              return s == null ? null : rupiah(s.remaining);
            },
            onChanged: _selectEnvelope,
          ),
          const SizedBox(height: 16),
          AmountField(controller: _amount, autofocus: !_isEdit && _envelopeId != null),
          if (_quick.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final n in _quick)
                    ActionChip(label: Text(rupiahShort(n)), onPressed: () => _amount.text = number(n)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'ngopi, makan, jajan ponakan…',
            ),
            onChanged: (_) => _loadSuggestions(),
          ),
          if (_suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in _suggestions)
                    InputChip(
                      avatar: const Icon(Icons.history, size: 16),
                      label: Text(s.note),
                      tooltip: widget.master.envelope(s.envelopeId)?.name,
                      onPressed: () {
                        _note.text = s.note;
                        if (_selectable(widget.master.envelope(s.envelopeId))) _selectEnvelope(s.envelopeId);
                        _loadSuggestions();
                      },
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event),
            label: Text(isSameDay(_date, DateTime.now()) ? 'Hari ini' : formatDate(_date)),
          ),
          const SizedBox(height: 20),
          if (_isEdit)
            Row(
              children: [
                TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: deficitColor),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                ),
                const Spacer(),
                FilledButton(onPressed: _busy ? null : () => _save(addAnother: false), child: const Text('Simpan')),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : () => _save(addAnother: true),
                    child: const Text('Simpan & tambah lagi'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : () => _save(addAnother: false),
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          if (_isEdit)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Dicatat ${formatDateTime(widget.editing!.createdAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// When an envelope goes negative, offer to cover it from envelopes with money left.
Future<void> offerDeficitCover(BuildContext context, WidgetRef ref, int envelopeId) async {
  final repo = ref.read(repositoryProvider);
  final c = await repo.activeCycle();
  if (c == null) return;
  final summary = await repo.summary(c.id);
  final target = summary.find(envelopeId);
  if (target == null || !target.isDeficit || !context.mounted) return;
  final shortfall = -target.remaining;
  final donors =
      summary.envelopes
          .where((e) => e.envelope.id != envelopeId && e.envelope.mode == EnvelopeMode.spending && e.remaining > 0)
          .toList()
        ..sort((a, b) => b.remaining.compareTo(a.remaining));

  final donor = await showDialog<EnvelopeSummary>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded, color: deficitColor),
      title: Text('${target.envelope.name} minus ${rupiah(shortfall)}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            donors.isEmpty
                ? 'Tidak ada pos lain yang masih punya sisa. Minus akan ditanyakan saat Gajian.'
                : 'Talangi dari pos yang masih ada sisa?',
          ),
          const SizedBox(height: 8),
          for (final d in donors.take(4))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(d.envelope.name),
              subtitle: Text('Sisa ${rupiah(d.remaining)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(c, d),
            ),
        ],
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Nanti saja'))],
    ),
  );
  if (donor == null || !context.mounted) return;
  final amount = shortfall < donor.remaining ? shortfall : donor.remaining;
  final ok = await attempt(
    context,
    () => repo.transfer(fromEnvelopeId: donor.envelope.id, toEnvelopeId: envelopeId, amount: amount),
  );
  if (ok && context.mounted) {
    showMessage(context, '${rupiah(amount)} dari ${donor.envelope.name} menalangi ${target.envelope.name}');
  }
}

// ═════════════════════════ Transfer between envelopes ═════════════════════════

Future<void> openTransferForm(BuildContext context, WidgetRef ref, {int? toEnvelopeId, int? fromEnvelopeId}) async {
  final master = ref.read(masterDataProvider).value;
  final summary = ref.read(homeDataProvider).value?.summary;
  if (master == null || summary == null) return;
  await showFormSheet(
    context,
    (c) => _TransferForm(master: master, summary: summary, to: toEnvelopeId, from: fromEnvelopeId),
  );
}

class _TransferForm extends ConsumerStatefulWidget {
  const _TransferForm({required this.master, required this.summary, this.to, this.from});
  final MasterData master;
  final CycleSummary summary;
  final int? to;
  final int? from;

  @override
  ConsumerState<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends ConsumerState<_TransferForm> {
  final _form = GlobalKey<FormState>();
  late int? _from = widget.from;
  late int? _to = widget.to;
  late final TextEditingController _amount;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final to = _to == null ? null : widget.summary.find(_to!);
    _amount = amountController(to != null && to.isDeficit ? -to.remaining : null);
  }

  @override
  Widget build(BuildContext context) {
    String remainingOf(Envelope e) => rupiah(widget.summary.find(e.id)?.remaining ?? 0);
    final available = _from == null ? null : widget.summary.find(_from!)?.remaining;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetTitle('Talangi / pindah dana', subtitle: 'Pindahkan sisa dana dari satu pos ke pos lain.'),
          EnvelopePicker(
            master: widget.master,
            value: _from,
            label: 'Dari pos',
            trailing: remainingOf,
            onChanged: (v) => setState(() => _from = v),
          ),
          const SizedBox(height: 16),
          EnvelopePicker(
            master: widget.master,
            value: _to,
            label: 'Ke pos',
            trailing: remainingOf,
            onChanged: (v) => setState(() => _to = v),
          ),
          const SizedBox(height: 16),
          AmountField(
            controller: _amount,
            helper: available == null ? null : 'Sisa pos asal ${rupiah(available)}',
            validator: (n) {
              if (n == null || n <= 0) return 'Isi nominal';
              if (available != null && n > available) return 'Melebihi sisa pos asal';
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              final ok = await attempt(
                context,
                () => ref
                    .read(repositoryProvider)
                    .transfer(
                      fromEnvelopeId: _from!,
                      toEnvelopeId: _to!,
                      amount: parseAmount(_amount.text)!,
                      note: _note.text,
                    ),
              );
              if (ok && context.mounted) Navigator.pop(context);
            },
            child: const Text('Pindahkan'),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════ Unexpected income ═════════════════════════

Future<void> openIncomeForm(BuildContext context, WidgetRef ref) async {
  final master = ref.read(masterDataProvider).value;
  if (master == null || ref.read(homeDataProvider).value?.summary == null) return;
  await showFormSheet(context, (c) => _IncomeForm(master: master));
}

class _IncomeForm extends ConsumerStatefulWidget {
  const _IncomeForm({required this.master});
  final MasterData master;

  @override
  ConsumerState<_IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends ConsumerState<_IncomeForm> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _rows = <({ValueNotifier<int?> envelope, TextEditingController amount})>[];

  @override
  void initState() {
    super.initState();
    _addRow();
  }

  void _addRow() => setState(() => _rows.add((envelope: ValueNotifier<int?>(null), amount: TextEditingController())));

  int get _total => _rows.fold(0, (a, r) => a + (parseAmount(r.amount.text) ?? 0));

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle(
          '+ Dana masuk',
          subtitle: 'Uang kaget yang mau dipakai bulan ini. Kalau langsung masuk Bibit, tidak perlu dicatat.',
        ),
        TextFormField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'Dari mana?', hintText: 'mis. bonus, THR, dikasih ortu'),
          validator: (s) => (s ?? '').trim().isEmpty ? 'Isi keterangan' : null,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < _rows.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: ValueListenableBuilder(
                    valueListenable: _rows[i].envelope,
                    builder: (c, v, _) => EnvelopePicker(
                      master: widget.master,
                      value: v,
                      label: 'Ke pos',
                      onChanged: (x) => _rows[i].envelope.value = x,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: AmountField(controller: _rows[i].amount, onChanged: (_) => setState(() {})),
                ),
                if (_rows.length > 1)
                  IconButton(onPressed: () => setState(() => _rows.removeAt(i)), icon: const Icon(Icons.close)),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _addRow,
            icon: const Icon(Icons.add),
            label: const Text('Bagi ke pos lain'),
          ),
        ),
        Text('Total ${rupiah(_total)}', textAlign: TextAlign.end),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            final split = <int, int>{};
            for (final r in _rows) {
              split[r.envelope.value!] = (split[r.envelope.value!] ?? 0) + parseAmount(r.amount.text)!;
            }
            final ok = await attempt(context, () => ref.read(repositoryProvider).addIncome(split, note: _note.text));
            if (ok && context.mounted) Navigator.pop(context);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

// ═════════════════════════ Adjust balance ═════════════════════════

Future<void> openAdjustBalance(BuildContext context, WidgetRef ref, EnvelopeSummary s) async {
  final controller = amountController(s.remaining > 0 ? s.remaining : null);
  final form = GlobalKey<FormState>();
  final actual = await showDialog<int>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('Sesuaikan ${s.envelope.name}'),
      content: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Sisa tercatat ${rupiah(s.remaining)}. Isi sisa uang yang sebenarnya; '
              'selisihnya dicatat sebagai penyesuaian.',
            ),
            const SizedBox(height: 16),
            AmountField(
              controller: controller,
              label: 'Sisa sebenarnya',
              autofocus: true,
              validator: (n) => n == null ? 'Isi sisa (boleh 0)' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(c, parseAmount(controller.text));
          },
          child: const Text('Sesuaikan'),
        ),
      ],
    ),
  );
  if (actual == null || !context.mounted) return;
  await attempt(
    context,
    () => ref.read(repositoryProvider).adjustBalance(envelopeId: s.envelope.id, actualRemaining: actual),
  );
}

// ═════════════════════════ Checklist envelopes ═════════════════════════

Future<void> toggleChecklist(BuildContext context, WidgetRef ref, EnvelopeSummary s) async {
  final repo = ref.read(repositoryProvider);
  if (s.checked) {
    final ok = await confirm(
      context,
      title: 'Batalkan "${s.envelope.name}"?',
      message: 'Tanda sudah dibayar dihapus dan sisa pos kembali.',
      confirmLabel: 'Batalkan',
    );
    if (ok && context.mounted) await attempt(context, () => repo.uncheck(s.envelope.id));
    return;
  }
  final controller = amountController(s.remaining > 0 ? s.remaining : s.envelope.planned);
  final form = GlobalKey<FormState>();
  final amount = await showDialog<int>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(s.envelope.name),
      content: Form(
        key: form,
        child: AmountField(controller: controller, label: 'Nominal dibayar/dipindah', autofocus: true),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(c, parseAmount(controller.text));
          },
          child: const Text('Tandai sudah'),
        ),
      ],
    ),
  );
  if (amount == null || !context.mounted) return;
  await attempt(context, () => repo.check(envelopeId: s.envelope.id, amount: amount));
}

// ═════════════════════════ Reserve & destinations ═════════════════════════

Future<void> openSendForm(BuildContext context, WidgetRef ref, {int? fromEnvelopeId}) async {
  final master = ref.read(masterDataProvider).value;
  final summary = ref.read(homeDataProvider).value?.summary;
  if (master == null || summary == null) return;
  if (master.activeDestinations.isEmpty) {
    showMessage(context, 'Belum ada tujuan transfer. Tambahkan di Pengaturan → Tujuan transfer.');
    return;
  }
  await showFormSheet(context, (c) => _SendForm(master: master, summary: summary, fromEnvelopeId: fromEnvelopeId));
}

class _SendForm extends ConsumerStatefulWidget {
  const _SendForm({required this.master, required this.summary, this.fromEnvelopeId});
  final MasterData master;
  final CycleSummary summary;
  final int? fromEnvelopeId;

  @override
  ConsumerState<_SendForm> createState() => _SendFormState();
}

class _SendFormState extends ConsumerState<_SendForm> {
  final _form = GlobalKey<FormState>();
  late bool _fromReserve = widget.fromEnvelopeId == null;
  late int? _envelope = widget.fromEnvelopeId;
  int? _destination;
  late final _amount = amountController(_fromReserve ? widget.summary.reserve : null);
  final _note = TextEditingController();

  int? get _available =>
      _fromReserve ? widget.summary.reserve : (_envelope == null ? null : widget.summary.find(_envelope!)?.remaining);

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetTitle('Kirim ke bank / e-wallet', subtitle: 'Dana keluar dari anggaran ke simpanan luar.'),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Dana mengendap')),
            ButtonSegment(value: false, label: Text('Dari pos')),
          ],
          selected: {_fromReserve},
          onSelectionChanged: (s) => setState(() => _fromReserve = s.first),
        ),
        const SizedBox(height: 16),
        if (!_fromReserve) ...[
          EnvelopePicker(
            master: widget.master,
            value: _envelope,
            label: 'Dari pos',
            trailing: (e) => rupiah(widget.summary.find(e.id)?.remaining ?? 0),
            onChanged: (v) => setState(() => _envelope = v),
          ),
          const SizedBox(height: 16),
        ],
        DropdownButtonFormField<int>(
          initialValue: _destination,
          items: [for (final d in widget.master.activeDestinations) DropdownMenuItem(value: d.id, child: Text(d.name))],
          onChanged: (v) => setState(() => _destination = v),
          decoration: const InputDecoration(labelText: 'Tujuan'),
          validator: (v) => v == null ? 'Pilih tujuan' : null,
        ),
        const SizedBox(height: 16),
        AmountField(
          controller: _amount,
          helper: _available == null ? null : 'Tersedia ${rupiah(_available!)}',
          validator: (n) {
            if (n == null || n <= 0) return 'Isi nominal';
            if (_available != null && n > _available!) return 'Melebihi dana tersedia';
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            final ok = await attempt(
              context,
              () => ref
                  .read(repositoryProvider)
                  .sendToDestination(
                    destinationId: _destination!,
                    fromEnvelopeId: _fromReserve ? null : _envelope,
                    amount: parseAmount(_amount.text)!,
                    note: _note.text,
                  ),
            );
            if (ok && context.mounted) Navigator.pop(context);
          },
          child: const Text('Kirim'),
        ),
      ],
    ),
  );
}

Future<void> openUseReserveForm(BuildContext context, WidgetRef ref) async {
  final master = ref.read(masterDataProvider).value;
  final summary = ref.read(homeDataProvider).value?.summary;
  if (master == null || summary == null) return;
  int? envelope;
  final controller = amountController(summary.reserve);
  final form = GlobalKey<FormState>();
  await showFormSheet(
    context,
    (c) => StatefulBuilder(
      builder: (c, setState) => Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle('Masukkan dana mengendap ke pos', subtitle: 'Tersedia ${rupiah(summary.reserve)}'),
            EnvelopePicker(master: master, value: envelope, onChanged: (v) => setState(() => envelope = v)),
            const SizedBox(height: 16),
            AmountField(
              controller: controller,
              validator: (n) {
                if (n == null || n <= 0) return 'Isi nominal';
                if (n > summary.reserve) return 'Melebihi dana mengendap';
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                if (!form.currentState!.validate()) return;
                final ok = await attempt(
                  c,
                  () => ref
                      .read(repositoryProvider)
                      .useReserve(toEnvelopeId: envelope!, amount: parseAmount(controller.text)!),
                );
                if (ok && c.mounted) Navigator.pop(c);
              },
              child: const Text('Masukkan'),
            ),
          ],
        ),
      ),
    ),
  );
}
