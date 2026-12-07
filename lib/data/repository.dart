import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/payday.dart';
import '../domain/summary.dart';
import 'database.dart';

/// Setting keys.
abstract final class SettingKey {
  static const baseSalary = 'base_salary';
  static const reminderTime = 'reminder_time'; // "HH:mm"
  static const reminderEnabled = 'reminder_enabled';
  static const lockEnabled = 'lock_enabled';
  static const deductionNames = 'deduction_names'; // JSON list
  static const additionNames = 'addition_names';
  static const lastEnvelope = 'last_envelope';
  static const lastBackupAt = 'last_backup_at'; // ISO-8601
  static const themeMode = 'theme_mode'; // system | light | dark
}

/// Note: error messages thrown as [StateError]/[ArgumentError] are shown to the
/// user, so they are written in Indonesian.
class Repository {
  Repository(this.db);

  final AppDatabase db;

  /// Emits whenever any table changes.
  Stream<void> get changes => db.tableUpdates().map((_) {});

  // ───────────────────────── Settings ─────────────────────────

  Future<String?> getSetting(String key) async {
    final r = await (db.select(db.settings)..where((t) => t.key.equals(key))).getSingleOrNull();
    return r?.value;
  }

  Future<void> setSetting(String key, String value) =>
      db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<int> baseSalary() async => int.tryParse(await getSetting(SettingKey.baseSalary) ?? '') ?? 0;

  Future<List<String>> rememberedNames(String key) async {
    final s = await getSetting(key);
    if (s == null) return [];
    return (jsonDecode(s) as List).cast<String>();
  }

  Future<void> rememberNames(String key, Iterable<String> names) async {
    final old = await rememberedNames(key);
    final merged = {...names.map((e) => e.trim()).where((e) => e.isNotEmpty), ...old}.toList();
    await setSetting(key, jsonEncode(merged.take(20).toList()));
  }

  // ───────────────────────── Master data ─────────────────────────

  Future<List<EnvelopeGroup>> groups() =>
      (db.select(db.envelopeGroups)..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();

  Future<List<Envelope>> envelopes() =>
      (db.select(db.envelopes)..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();

  Future<List<Destination>> destinations() =>
      (db.select(db.destinations)..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();

  Future<int> _nextOrder(TableInfo table, GeneratedColumn<int> column) async {
    final q = db.selectOnly(table)..addColumns([column.max()]);
    final r = await q.getSingle();
    return (r.read(column.max()) ?? -1) + 1;
  }

  Future<int> addGroup(String name) async => db
      .into(db.envelopeGroups)
      .insert(
        EnvelopeGroupsCompanion.insert(
          name: name.trim(),
          sortOrder: Value(await _nextOrder(db.envelopeGroups, db.envelopeGroups.sortOrder)),
        ),
      );

  Future<void> updateGroup(int id, {String? name, bool? archived}) =>
      (db.update(db.envelopeGroups)..where((t) => t.id.equals(id))).write(
        EnvelopeGroupsCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          archived: archived == null ? const Value.absent() : Value(archived),
        ),
      );

  Future<void> reorderGroups(List<int> ids) => db.transaction(() async {
    for (var i = 0; i < ids.length; i++) {
      await (db.update(
        db.envelopeGroups,
      )..where((t) => t.id.equals(ids[i]))).write(EnvelopeGroupsCompanion(sortOrder: Value(i)));
    }
  });

  Future<int> addEnvelope({
    required int groupId,
    required String name,
    required EnvelopeMode mode,
    int planned = 0,
  }) async => db
      .into(db.envelopes)
      .insert(
        EnvelopesCompanion.insert(
          groupId: groupId,
          name: name.trim(),
          mode: mode,
          planned: Value(planned),
          sortOrder: Value(await _nextOrder(db.envelopes, db.envelopes.sortOrder)),
        ),
      );

  Future<void> updateEnvelope(int id, {String? name, int? groupId, EnvelopeMode? mode, bool? archived, int? planned}) =>
      (db.update(db.envelopes)..where((t) => t.id.equals(id))).write(
        EnvelopesCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          groupId: groupId == null ? const Value.absent() : Value(groupId),
          mode: mode == null ? const Value.absent() : Value(mode),
          archived: archived == null ? const Value.absent() : Value(archived),
          planned: planned == null ? const Value.absent() : Value(planned),
        ),
      );

  Future<void> reorderEnvelopes(List<int> ids) => db.transaction(() async {
    for (var i = 0; i < ids.length; i++) {
      await (db.update(db.envelopes)..where((t) => t.id.equals(ids[i]))).write(EnvelopesCompanion(sortOrder: Value(i)));
    }
  });

  /// Saves the allocation plan for the next payday. Never touches the running cycle.
  Future<void> savePlan(Map<int, int> planned) => db.transaction(() async {
    for (final e in planned.entries) {
      await updateEnvelope(e.key, planned: e.value);
    }
  });

  Future<int> addDestination(String name) async => db
      .into(db.destinations)
      .insert(
        DestinationsCompanion.insert(
          name: name.trim(),
          sortOrder: Value(await _nextOrder(db.destinations, db.destinations.sortOrder)),
        ),
      );

  Future<void> updateDestination(int id, {String? name, bool? archived}) =>
      (db.update(db.destinations)..where((t) => t.id.equals(id))).write(
        DestinationsCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          archived: archived == null ? const Value.absent() : Value(archived),
        ),
      );

  // ───────────────────────── Cycles ─────────────────────────

  Future<Cycle?> activeCycle() =>
      (db.select(db.cycles)
            ..where((t) => t.status.equalsValue(CycleStatus.active))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<List<Cycle>> cycles() => (db.select(db.cycles)..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).get();

  Future<Cycle> cycle(int id) => (db.select(db.cycles)..where((t) => t.id.equals(id))).getSingle();

  Future<CycleSummary> summary(int cycleId) async => summarizeCycle(
    cycle: await cycle(cycleId),
    envelopes: await envelopes(),
    groups: await groups(),
    allocations: await (db.select(db.allocations)..where((t) => t.cycleId.equals(cycleId))).get(),
    expenses: await (db.select(db.expenses)..where((t) => t.cycleId.equals(cycleId))).get(),
    movements: await (db.select(db.movements)..where((t) => t.cycleId.equals(cycleId))).get(),
  );

  Future<List<SalaryItem>> salaryItems(int cycleId) =>
      (db.select(db.salaryItems)..where((t) => t.cycleId.equals(cycleId))).get();

  Future<List<Movement>> movements(int cycleId) =>
      (db.select(db.movements)
            ..where((t) => t.cycleId.equals(cycleId))
            ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
          .get();

  Future<Cycle> _requireActive() async {
    final c = await activeCycle();
    if (c == null) throw StateError('Belum ada siklus berjalan. Lakukan Gajian dulu.');
    return c;
  }

  Future<void> _requireOpen(int cycleId) async {
    if ((await cycle(cycleId)).status == CycleStatus.closed) {
      throw StateError('Siklus sudah ditutup dan terkunci.');
    }
  }

  // ───────────────────────── Expenses ─────────────────────────

  Future<int> addExpense({
    required int envelopeId,
    required DateTime date,
    required int amount,
    String note = '',
    ExpenseKind kind = ExpenseKind.expense,
  }) async {
    final c = await _requireActive();
    if (kind == ExpenseKind.expense) {
      await setSetting(SettingKey.lastEnvelope, '$envelopeId');
    }
    return db
        .into(db.expenses)
        .insert(
          ExpensesCompanion.insert(
            cycleId: c.id,
            envelopeId: envelopeId,
            date: date,
            amount: amount,
            note: Value(note.trim()),
            kind: kind,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<Expense> expense(int id) => (db.select(db.expenses)..where((t) => t.id.equals(id))).getSingle();

  Future<void> updateExpense(int id, {int? envelopeId, DateTime? date, int? amount, String? note}) async {
    await _requireOpen((await expense(id)).cycleId);
    await (db.update(db.expenses)..where((t) => t.id.equals(id))).write(
      ExpensesCompanion(
        envelopeId: envelopeId == null ? const Value.absent() : Value(envelopeId),
        date: date == null ? const Value.absent() : Value(date),
        amount: amount == null ? const Value.absent() : Value(amount),
        note: note == null ? const Value.absent() : Value(note.trim()),
      ),
    );
  }

  Future<void> deleteExpense(int id) async {
    await _requireOpen((await expense(id)).cycleId);
    await (db.delete(db.expenses)..where((t) => t.id.equals(id))).go();
  }

  Future<List<Expense>> searchExpenses({
    int? cycleId,
    int? envelopeId,
    String? text,
    DateTime? from,
    DateTime? until,
    int? limit,
  }) {
    final q = db.select(db.expenses);
    if (cycleId != null) q.where((t) => t.cycleId.equals(cycleId));
    if (envelopeId != null) q.where((t) => t.envelopeId.equals(envelopeId));
    if (text != null && text.trim().isNotEmpty) {
      q.where((t) => t.note.lower().like('%${text.trim().toLowerCase()}%'));
    }
    if (from != null) q.where((t) => t.date.isBiggerOrEqualValue(from));
    if (until != null) q.where((t) => t.date.isSmallerThanValue(until));
    q.orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]);
    if (limit != null) q.limit(limit);
    return q.get();
  }

  Future<bool> hasExpenseOn(DateTime day) async {
    final a = DateTime(day.year, day.month, day.day);
    final r =
        await (db.select(db.expenses)
              ..where((t) => t.kind.equalsValue(ExpenseKind.expense))
              ..where((t) => t.date.isBiggerOrEqualValue(a))
              ..where((t) => t.date.isSmallerThanValue(a.add(const Duration(days: 1))))
              ..limit(1))
            .get();
    return r.isNotEmpty;
  }

  /// Recent distinct notes containing [typed], with the envelope last used for each.
  Future<List<({String note, int envelopeId})>> noteSuggestions(String typed) async {
    final word = typed.trim().toLowerCase();
    final rows =
        await (db.select(db.expenses)
              ..where((t) => t.kind.equalsValue(ExpenseKind.expense))
              ..where((t) => t.note.equals('').not())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(500))
            .get();
    final found = <String, ({String note, int envelopeId})>{};
    for (final r in rows) {
      final n = r.note.toLowerCase();
      if (word.isNotEmpty && !n.contains(word)) continue;
      found.putIfAbsent(n, () => (note: r.note, envelopeId: r.envelopeId));
      if (found.length >= 8) break;
    }
    final list = found.values.toList();
    list.sort((a, b) {
      final pa = a.note.toLowerCase().startsWith(word) ? 0 : 1;
      final pb = b.note.toLowerCase().startsWith(word) ? 0 : 1;
      return pa.compareTo(pb);
    });
    return list;
  }

  /// The most frequently used amounts in this envelope (max 4, ascending).
  Future<List<int>> quickAmounts(int envelopeId) async {
    final rows =
        await (db.select(db.expenses)
              ..where((t) => t.envelopeId.equals(envelopeId))
              ..where((t) => t.kind.equalsValue(ExpenseKind.expense))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(200))
            .get();
    final count = <int, int>{};
    for (final r in rows) {
      count[r.amount] = (count[r.amount] ?? 0) + 1;
    }
    final sorted = count.entries.toList()
      ..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
    return sorted.take(4).map((e) => e.key).toList()..sort();
  }

  Future<int?> lastEnvelope() async => int.tryParse(await getSetting(SettingKey.lastEnvelope) ?? '');

  // ───────────────────────── Money movements ─────────────────────────

  Future<void> _move({
    required MovementKind kind,
    required int amount,
    int? fromEnvelopeId,
    int? toEnvelopeId,
    int? destinationId,
    String note = '',
  }) async {
    if (amount <= 0) throw ArgumentError('Nominal harus lebih dari 0.');
    final c = await _requireActive();
    await db
        .into(db.movements)
        .insert(
          MovementsCompanion.insert(
            cycleId: c.id,
            kind: kind,
            date: DateTime.now(),
            fromEnvelopeId: Value(fromEnvelopeId),
            toEnvelopeId: Value(toEnvelopeId),
            destinationId: Value(destinationId),
            amount: amount,
            note: Value(note.trim()),
          ),
        );
  }

  /// Cover ("talangi") / move money between envelopes.
  Future<void> transfer({
    required int fromEnvelopeId,
    required int toEnvelopeId,
    required int amount,
    String note = '',
  }) async {
    if (fromEnvelopeId == toEnvelopeId) throw ArgumentError('Pos asal dan tujuan sama.');
    await _move(
      kind: MovementKind.transfer,
      fromEnvelopeId: fromEnvelopeId,
      toEnvelopeId: toEnvelopeId,
      amount: amount,
      note: note,
    );
  }

  /// Unexpected income split across envelopes.
  Future<void> addIncome(Map<int, int> toEnvelopes, {String note = ''}) => db.transaction(() async {
    for (final e in toEnvelopes.entries.where((e) => e.value > 0)) {
      await _move(kind: MovementKind.income, toEnvelopeId: e.key, amount: e.value, note: note);
    }
  });

  Future<void> useReserve({required int toEnvelopeId, required int amount}) =>
      _move(kind: MovementKind.fromReserve, toEnvelopeId: toEnvelopeId, amount: amount);

  /// Send money to an outside destination. [fromEnvelopeId] null = from reserve.
  Future<void> sendToDestination({
    required int destinationId,
    required int amount,
    int? fromEnvelopeId,
    String note = '',
  }) => _move(
    kind: MovementKind.toDestination,
    destinationId: destinationId,
    fromEnvelopeId: fromEnvelopeId,
    amount: amount,
    note: note,
  );

  Future<void> deleteMovement(int id) async {
    final m = await (db.select(db.movements)..where((t) => t.id.equals(id))).getSingle();
    await _requireOpen(m.cycleId);
    if (m.fromPayday) throw StateError('Catatan dari proses gajian tidak bisa dihapus.');
    await (db.delete(db.movements)..where((t) => t.id.equals(id))).go();
  }

  /// Enter the actual remaining amount; the difference becomes an adjustment.
  Future<void> adjustBalance({required int envelopeId, required int actualRemaining}) async {
    final c = await _requireActive();
    final e = (await summary(c.id)).find(envelopeId);
    final diff = (e?.remaining ?? 0) - actualRemaining;
    if (diff == 0) return;
    await addExpense(
      envelopeId: envelopeId,
      date: DateTime.now(),
      amount: diff,
      note: 'Penyesuaian saldo',
      kind: ExpenseKind.adjustment,
    );
  }

  /// Mark a checklist envelope as paid.
  Future<void> check({required int envelopeId, required int amount}) async {
    await uncheck(envelopeId);
    await addExpense(
      envelopeId: envelopeId,
      date: DateTime.now(),
      amount: amount,
      note: 'Sudah dibayar',
      kind: ExpenseKind.checklist,
    );
  }

  Future<void> uncheck(int envelopeId) async {
    final c = await _requireActive();
    await (db.delete(db.expenses)
          ..where((t) => t.cycleId.equals(c.id))
          ..where((t) => t.envelopeId.equals(envelopeId))
          ..where((t) => t.kind.equalsValue(ExpenseKind.checklist)))
        .go();
  }

  // ───────────────────────── Payday ─────────────────────────

  /// Closes the running cycle and opens a new one according to [plan].
  /// Runs in one database transaction: on failure nothing changes.
  Future<int> payday(PaydayPlan plan, {DateTime? at}) => db.transaction(() async {
    final now = at ?? DateTime.now();
    final old = await activeCycle();
    final oldSummary = old == null ? null : await summary(old.id);

    final ev = evaluatePayday(
      oldSummary ??
          CycleSummary(
            cycle: Cycle(
              id: -1,
              startedAt: now,
              status: CycleStatus.active,
              baseSalary: 0,
              reserveIn: 0,
              deficitFromSalary: 0,
            ),
            envelopes: const [],
            reserve: 0,
          ),
      plan,
    );
    if (!ev.isValid) throw StateError(ev.errors.join('\n'));

    if (old != null) {
      await (db.update(db.cycles)..where((t) => t.id.equals(old.id))).write(
        CyclesCompanion(status: const Value(CycleStatus.closed), closedAt: Value(now)),
      );
      for (final e in plan.leftoverToDestinations.entries.where((e) => e.value > 0)) {
        await db
            .into(db.movements)
            .insert(
              MovementsCompanion.insert(
                cycleId: old.id,
                kind: MovementKind.closingToDestination,
                date: now,
                destinationId: Value(e.key),
                amount: e.value,
                fromPayday: const Value(true),
              ),
            );
      }
      for (final d in oldSummary!.deficits) {
        if (plan.deficitHandling[d.envelope.id] != DeficitHandling.fromLeftover) continue;
        await db
            .into(db.movements)
            .insert(
              MovementsCompanion.insert(
                cycleId: old.id,
                kind: MovementKind.closingCoverDeficit,
                date: now,
                toEnvelopeId: Value(d.envelope.id),
                amount: -d.remaining,
                fromPayday: const Value(true),
              ),
            );
      }
    }

    final newId = await db
        .into(db.cycles)
        .insert(
          CyclesCompanion.insert(
            startedAt: now,
            status: CycleStatus.active,
            baseSalary: Value(plan.baseSalary),
            reserveIn: Value(ev.newReserve),
            deficitFromSalary: Value(ev.deficitFromSalary),
            previousCycleId: Value(old?.id),
          ),
        );

    Future<void> salaryLine(SalaryItemType type, SalaryLine l) => db
        .into(db.salaryItems)
        .insert(SalaryItemsCompanion.insert(cycleId: newId, type: type, name: l.name.trim(), amount: l.amount));
    for (final l in plan.deductions) {
      await salaryLine(SalaryItemType.deduction, l);
    }
    for (final l in plan.additions) {
      await salaryLine(SalaryItemType.addition, l);
    }

    for (final e in plan.allocations.entries) {
      await db
          .into(db.allocations)
          .insert(AllocationsCompanion.insert(cycleId: newId, envelopeId: e.key, amount: e.value));
      await updateEnvelope(e.key, planned: e.value);
    }

    Future<void> newMovement(MovementKind kind, int amount, {int? from, int? to}) => db
        .into(db.movements)
        .insert(
          MovementsCompanion.insert(
            cycleId: newId,
            kind: kind,
            date: now,
            fromEnvelopeId: Value(from),
            toEnvelopeId: Value(to),
            amount: amount,
            fromPayday: const Value(true),
          ),
        );

    for (final e in plan.leftoverToEnvelopes.entries.where((e) => e.value > 0)) {
      await newMovement(MovementKind.carryIn, e.value, to: e.key);
    }
    if (oldSummary != null) {
      for (final d in oldSummary.deficits) {
        if (plan.deficitHandling[d.envelope.id] == DeficitHandling.fromSameEnvelope) {
          await newMovement(MovementKind.carryDeficit, -d.remaining, from: d.envelope.id);
        }
      }
    }

    await setSetting(SettingKey.baseSalary, '${plan.baseSalary}');
    await rememberNames(SettingKey.deductionNames, plan.deductions.map((e) => e.name));
    await rememberNames(SettingKey.additionNames, plan.additions.map((e) => e.name));
    return newId;
  });

  /// A payday can be undone while the new cycle has no expenses or manual movements.
  Future<bool> canUndoPayday() async {
    final c = await activeCycle();
    if (c == null || c.previousCycleId == null) return false;
    final e =
        await (db.select(db.expenses)
              ..where((t) => t.cycleId.equals(c.id))
              ..limit(1))
            .get();
    if (e.isNotEmpty) return false;
    final m =
        await (db.select(db.movements)
              ..where((t) => t.cycleId.equals(c.id))
              ..where((t) => t.fromPayday.equals(false))
              ..limit(1))
            .get();
    return m.isEmpty;
  }

  Future<void> undoPayday() => db.transaction(() async {
    if (!await canUndoPayday()) {
      throw StateError('Gajian tidak bisa dibatalkan karena siklus baru sudah ada catatan.');
    }
    final current = (await activeCycle())!;
    final oldId = current.previousCycleId!;
    await _deleteCycleContents(current.id);
    await (db.delete(db.cycles)..where((t) => t.id.equals(current.id))).go();
    await (db.delete(db.movements)
          ..where((t) => t.cycleId.equals(oldId))
          ..where((t) => t.fromPayday.equals(true)))
        .go();
    await (db.update(db.cycles)..where((t) => t.id.equals(oldId))).write(
      const CyclesCompanion(status: Value(CycleStatus.active), closedAt: Value(null)),
    );
  });

  Future<void> _deleteCycleContents(int id) async {
    await (db.delete(db.expenses)..where((t) => t.cycleId.equals(id))).go();
    await (db.delete(db.movements)..where((t) => t.cycleId.equals(id))).go();
    await (db.delete(db.allocations)..where((t) => t.cycleId.equals(id))).go();
    await (db.delete(db.salaryItems)..where((t) => t.cycleId.equals(id))).go();
  }

  // ───────────────────────── Retention ─────────────────────────

  /// Closed cycles that ended more than one year ago.
  Future<List<Cycle>> expiredCycles([DateTime? now]) {
    final limit = (now ?? DateTime.now()).subtract(const Duration(days: 365));
    return (db.select(db.cycles)
          ..where((t) => t.status.equalsValue(CycleStatus.closed))
          ..where((t) => t.closedAt.isSmallerThanValue(limit))
          ..orderBy([(t) => OrderingTerm(expression: t.startedAt)]))
        .get();
  }

  /// Fully deletes cycles and their contents. Only called after the user agrees.
  Future<void> deleteCycles(List<int> ids) => db.transaction(() async {
    for (final id in ids) {
      if ((await cycle(id)).status != CycleStatus.closed) {
        throw StateError('Siklus berjalan tidak boleh dihapus.');
      }
      await _deleteCycleContents(id);
      await (db.update(
        db.cycles,
      )..where((t) => t.previousCycleId.equals(id))).write(const CyclesCompanion(previousCycleId: Value(null)));
      await (db.delete(db.cycles)..where((t) => t.id.equals(id))).go();
    }
  });

  // ───────────────────────── Backup ─────────────────────────

  static const backupApp = 'monthly_finance_assistant';
  static const backupVersion = 1;

  Future<String> exportJson() async {
    final data = <String, dynamic>{
      'app': backupApp,
      'version': backupVersion,
      'createdAt': DateTime.now().toIso8601String(),
    };
    for (final t in db.orderedTables) {
      final rows = await db.select(t).get();
      data[t.actualTableName] = rows.map((r) => (r as DataClass).toJson()).toList();
    }
    return const JsonEncoder.withIndent(' ').convert(data);
  }

  /// Replaces ALL data with the backup contents.
  Future<void> importJson(String content) async {
    final data = jsonDecode(content) as Map<String, dynamic>;
    if (data['app'] != backupApp) {
      throw const FormatException('File ini bukan backup Asisten Keuangan Bulanan.');
    }
    if ((data['version'] as int? ?? 0) > backupVersion) {
      throw const FormatException('Backup dibuat oleh versi aplikasi yang lebih baru.');
    }
    final readers = <String, Insertable Function(Map<String, dynamic>)>{
      db.envelopeGroups.actualTableName: EnvelopeGroup.fromJson,
      db.envelopes.actualTableName: Envelope.fromJson,
      db.destinations.actualTableName: Destination.fromJson,
      db.cycles.actualTableName: Cycle.fromJson,
      db.salaryItems.actualTableName: SalaryItem.fromJson,
      db.allocations.actualTableName: Allocation.fromJson,
      db.expenses.actualTableName: Expense.fromJson,
      db.movements.actualTableName: Movement.fromJson,
      db.settings.actualTableName: Setting.fromJson,
    };
    await db.transaction(() async {
      for (final t in db.orderedTables.reversed) {
        await db.delete(t).go();
      }
      for (final t in db.orderedTables) {
        final rows = (data[t.actualTableName] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(readers[t.actualTableName]!)
            .toList();
        await db.batch((b) => b.insertAll(t, rows));
      }
    });
  }
}
