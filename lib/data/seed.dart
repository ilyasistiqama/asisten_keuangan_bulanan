import 'package:drift/drift.dart';

import 'database.dart';
import 'repository.dart';

/// First launch: generic groups and envelopes with no amounts and no running cycle,
/// so a new user starts from "Gajian". Names are user-facing (Indonesian).
Future<void> seedIfEmpty(Repository repo) async {
  final any = await (repo.db.select(repo.db.envelopeGroups)..limit(1)).get();
  if (any.isNotEmpty) return;
  await repo.db.transaction(() => _defaults(repo));
}

const _spending = EnvelopeMode.spending, _checklist = EnvelopeMode.checklist;

/// Default envelopes per group, with the plan amounts the demo data uses.
const _defaultEnvelopes = {
  'Kebutuhan Hidup': [
    ('Makan & Minum', _spending, 900000),
    ('Bensin', _spending, 400000),
    ('Belanja Bulanan', _spending, 600000),
    ('Pulsa & Paket Data', _spending, 100000),
    ('Servis Kendaraan', _spending, 200000),
  ],
  'Pengeluaran Tetap': [
    ('Listrik', _checklist, 250000),
    ('Internet Rumah', _checklist, 300000),
    ('Air', _checklist, 100000),
    ('BPJS Kesehatan', _checklist, 150000),
  ],
  'Tabungan & Investasi': [
    ('Dana Darurat', _checklist, 500000),
    ('Tabungan', _checklist, 1000000),
    ('Investasi', _checklist, 300000),
  ],
};

/// Creates the default groups and envelopes; returns envelope ids by name.
Future<Map<String, int>> _defaults(Repository repo, {bool withPlan = false}) async {
  final ids = <String, int>{};
  for (final MapEntry(key: group, value: envelopes) in _defaultEnvelopes.entries) {
    final groupId = await repo.addGroup(group);
    for (final (name, mode, planned) in envelopes) {
      ids[name] = await repo.addEnvelope(groupId: groupId, name: name, mode: mode, planned: withPlan ? planned : 0);
    }
  }
  await repo.setSetting(SettingKey.reminderTime, '21:00');
  await repo.setSetting(SettingKey.reminderEnabled, 'true');
  await repo.setSetting(SettingKey.lockEnabled, 'false');
  await repo.setSetting(SettingKey.deductionNames, '["Denda keterlambatan"]');
  return ids;
}

/// Fictional demo data for tests and screenshots: default envelopes with a plan,
/// one destination, and a running cycle with a few records.
///
/// Spending envelopes end at: budget 2.300.000, spent 229.000, remaining 2.071.000;
/// every checklist envelope is paid; reserve carried in 50.000.
Future<void> seedDemo(Repository repo, {DateTime? startedAt}) async {
  final db = repo.db;
  final start = startedAt ?? DateTime(2026, 12, 1, 8);

  await db.transaction(() async {
    final id = await _defaults(repo, withPlan: true);
    await repo.addDestination('Rekening Tabungan');
    await repo.setSetting(SettingKey.baseSalary, '5000000');

    final cycleId = await db
        .into(db.cycles)
        .insert(
          CyclesCompanion.insert(
            startedAt: start,
            status: CycleStatus.active,
            baseSalary: const Value(5000000),
            reserveIn: const Value(50000),
          ),
        );

    final checklist = <int>[];
    for (final group in _defaultEnvelopes.values) {
      for (final (name, mode, amount) in group) {
        await db
            .into(db.allocations)
            .insert(AllocationsCompanion.insert(cycleId: cycleId, envelopeId: id[name]!, amount: amount));
        if (mode == _checklist) checklist.add(id[name]!);
      }
    }

    // Checklist envelopes of this cycle are all paid already.
    final planned = {
      for (final g in _defaultEnvelopes.values)
        for (final (n, _, a) in g) id[n]!: a,
    };
    for (final envelopeId in checklist) {
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              cycleId: cycleId,
              envelopeId: envelopeId,
              date: start,
              amount: planned[envelopeId]!,
              note: const Value('Sudah dibayar'),
              kind: ExpenseKind.checklist,
              createdAt: start,
            ),
          );
    }

    await db
        .into(db.movements)
        .insert(
          MovementsCompanion.insert(
            cycleId: cycleId,
            kind: MovementKind.income,
            date: start,
            toEnvelopeId: Value(id['Belanja Bulanan']!),
            amount: 100000,
            note: const Value('Uang kaget'),
          ),
        );

    final log = <(String, int, String, ExpenseKind)>[
      ('Makan & Minum', 25000, 'Makan siang', ExpenseKind.expense),
      ('Makan & Minum', 15000, 'Ngopi', ExpenseKind.expense),
      ('Bensin', 50000, 'Isi bensin', ExpenseKind.expense),
      ('Belanja Bulanan', 120000, 'Belanja mingguan', ExpenseKind.expense),
      ('Makan & Minum', 12000, 'Sarapan', ExpenseKind.expense),
      ('Belanja Bulanan', 6500, 'Biaya admin transfer', ExpenseKind.expense),
      ('Belanja Bulanan', 500, 'Penyesuaian saldo', ExpenseKind.adjustment),
    ];
    for (var i = 0; i < log.length; i++) {
      final (name, amount, note, kind) = log[i];
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              cycleId: cycleId,
              envelopeId: id[name]!,
              date: start,
              amount: amount,
              note: Value(note),
              kind: kind,
              createdAt: start.add(Duration(minutes: i + 1)),
            ),
          );
    }
  });
}
