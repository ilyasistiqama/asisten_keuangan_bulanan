import 'package:asisten_keuangan_bulanan/data/database.dart';
import 'package:asisten_keuangan_bulanan/data/repository.dart';
import 'package:asisten_keuangan_bulanan/data/seed.dart';
import 'package:asisten_keuangan_bulanan/domain/payday.dart';
import 'package:asisten_keuangan_bulanan/domain/summary.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ledger scenarios on fictional data (lib/data/seed.dart `seedDemo`):
/// every balance is checked to the rupiah.
void main() {
  // The backup test deliberately opens two separate in-memory databases.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late Repository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
  });
  tearDown(() => db.close());

  Future<int> envelopeId(String name) async => (await repo.envelopes()).firstWhere((e) => e.name == name).id;

  Future<CycleSummary> active() async => repo.summary((await repo.activeCycle())!.id);

  group('First launch', () {
    test('creates generic envelopes without amounts or a running cycle', () async {
      await seedIfEmpty(repo);
      expect((await repo.groups()).length, 3);
      expect(await repo.activeCycle(), isNull);
      expect((await repo.envelopes()).every((e) => e.planned == 0), isTrue);
      await seedIfEmpty(repo); // idempotent
      expect((await repo.groups()).length, 3);
    });
  });

  group('Demo running cycle', () {
    test('balances match the seeded records', () async {
      await seedDemo(repo);
      final s = await active();
      final living = (await repo.groups()).first.id;
      final list = s.envelopes.where((e) => e.envelope.groupId == living).toList();

      EnvelopeSummary by(String n) => list.firstWhere((e) => e.envelope.name == n);

      expect(by('Servis Kendaraan').remaining, 200000);
      expect(by('Pulsa & Paket Data').remaining, 100000);
      expect(by('Belanja Bulanan').budget, 700000);
      expect(by('Belanja Bulanan').spent, 127000);
      expect(by('Belanja Bulanan').remaining, 573000);
      expect(by('Bensin').remaining, 350000);
      expect(by('Makan & Minum').spent, 52000);
      expect(by('Makan & Minum').remaining, 848000);

      expect(list.fold(0, (a, e) => a + e.allocated), 2200000);
      expect(list.fold(0, (a, e) => a + e.budget), 2300000);
      expect(list.fold(0, (a, e) => a + e.spent), 229000);
      expect(list.fold(0, (a, e) => a + e.remaining), 2071000);
      expect(s.reserve, 50000);

      for (final e in s.envelopes.where((e) => e.envelope.groupId != living)) {
        expect(e.remaining, 0, reason: e.envelope.name);
        if (e.allocated > 0) expect(e.checked, isTrue, reason: e.envelope.name);
      }
    });
  });

  group('Closing a cycle (11 steps)', () {
    late Map<String, int> id;
    late int haircutId;

    setUp(() async {
      final g = await repo.addGroup('Kebutuhan Hidup');
      id = {};
      for (final n in ['Service', 'Fuel', 'Meals', 'Breakfast', 'Groceries', 'Data', 'AI']) {
        id[n] = await repo.addEnvelope(groupId: g, name: n, mode: EnvelopeMode.spending);
      }
      final cycleId = await db
          .into(db.cycles)
          .insert(CyclesCompanion.insert(startedAt: DateTime(2026, 11, 1), status: CycleStatus.active));
      // State before step 1: (allocation, spent).
      final start = {
        'Service': (200000, 0),
        'Fuel': (400000, 380000),
        'Meals': (300000, 305000),
        'Breakfast': (150000, 150000),
        'Groceries': (500000, 500000),
        'Data': (100000, 100000),
        'AI': (50000, 50000),
      };
      for (final e in start.entries) {
        await db
            .into(db.allocations)
            .insert(AllocationsCompanion.insert(cycleId: cycleId, envelopeId: id[e.key]!, amount: e.value.$1));
        if (e.value.$2 > 0) {
          await repo.addExpense(envelopeId: id[e.key]!, date: DateTime(2026, 11, 2), amount: e.value.$2);
        }
      }
      haircutId = await repo.addExpense(
        envelopeId: id['Meals']!,
        date: DateTime(2026, 11, 20),
        amount: 20000,
        note: 'Potong rambut',
      );
    });

    test('ends exactly at the expected closing balances', () async {
      Future<int> remaining(String n) async => (await active()).find(id[n]!)!.remaining;
      Future<int> total() async => (await active()).totalRemaining;

      expect(await remaining('Meals'), -25000);
      expect(await total(), 195000);

      // 1. Haircut moved to Groceries.
      await repo.updateExpense(haircutId, envelopeId: id['Groceries']);
      expect(await remaining('Meals'), -5000);
      expect(await remaining('Groceries'), -20000);
      expect(await total(), 195000);

      // 2. Motorbike service 80,000.
      await repo.addExpense(envelopeId: id['Service']!, date: DateTime(2026, 11, 21), amount: 80000);
      expect(await total(), 115000);

      // 3. Cover deficits from Service.
      await repo.transfer(fromEnvelopeId: id['Service']!, toEnvelopeId: id['Meals']!, amount: 5000);
      await repo.transfer(fromEnvelopeId: id['Service']!, toEnvelopeId: id['Groceries']!, amount: 20000);
      expect(await remaining('Service'), 95000);

      // 4–5. Service → Fuel 30,000; Service → Groceries 50,000.
      await repo.transfer(fromEnvelopeId: id['Service']!, toEnvelopeId: id['Fuel']!, amount: 30000);
      await repo.transfer(fromEnvelopeId: id['Service']!, toEnvelopeId: id['Groceries']!, amount: 50000);
      expect(await remaining('Fuel'), 50000);
      expect(await remaining('Service'), 15000);
      expect(await total(), 115000);

      // 6. Service remainder adjusted to 10,000.
      await repo.adjustBalance(envelopeId: id['Service']!, actualRemaining: 10000);
      expect(await total(), 110000);

      // 7. Fuel 50,000.
      await repo.addExpense(envelopeId: id['Fuel']!, date: DateTime(2026, 11, 25), amount: 50000);
      expect(await total(), 60000);

      // 8. Service remainder to Meals.
      await repo.transfer(fromEnvelopeId: id['Service']!, toEnvelopeId: id['Meals']!, amount: 10000);

      // 9–10. Meals 15,000 twice; shared fuel 25,000 paid from Groceries.
      await repo.addExpense(envelopeId: id['Meals']!, date: DateTime(2026, 11, 28), amount: 15000);
      expect(await total(), 45000);
      await repo.addExpense(envelopeId: id['Meals']!, date: DateTime(2026, 11, 29), amount: 15000);
      await repo.addExpense(
        envelopeId: id['Groceries']!,
        date: DateTime(2026, 11, 29),
        amount: 25000,
        note: 'Bensin urunan',
      );
      expect(await remaining('Meals'), -20000);
      expect(await total(), 5000);

      // 11. Meals deficit covered by Groceries.
      await repo.transfer(fromEnvelopeId: id['Groceries']!, toEnvelopeId: id['Meals']!, amount: 20000);

      final s = await active();
      final expected = {
        'Service': (85000, 0),
        'Fuel': (430000, 0),
        'Meals': (335000, 0),
        'Breakfast': (150000, 0),
        'Groceries': (550000, 5000),
        'Data': (100000, 0),
        'AI': (50000, 0),
      };
      for (final e in expected.entries) {
        final x = s.find(id[e.key]!)!;
        expect(x.budget, e.value.$1, reason: 'final allocation ${e.key}');
        expect(x.remaining, e.value.$2, reason: 'remaining ${e.key}');
      }
      expect(s.totalBudget, 1700000);
      expect(s.totalRemaining, 5000);
    });
  });

  group('Payday', () {
    setUp(() => seedDemo(repo));

    test('leftover split into envelopes, a destination, and reserve', () async {
      final old = await active();
      expect(old.distributableLeftover, 2071000 + 50000);

      final meals = await envelopeId('Makan & Minum');
      final fuel = await envelopeId('Bensin');
      final dest = (await repo.destinations()).first.id;
      final planned = {for (final e in await repo.envelopes()) e.id: e.planned};

      final plan = PaydayPlan(
        baseSalary: 5000000,
        deductions: const [SalaryLine('Denda keterlambatan', 15001)],
        leftoverToEnvelopes: {meals: 25000, fuel: 15000},
        leftoverToDestinations: {dest: 2000000},
        allocations: planned,
      );
      final ev = evaluatePayday(old, plan);
      expect(ev.isValid, isTrue, reason: ev.errors.join());
      expect(ev.netSalary, 5000000 - 15001);
      expect(ev.newReserve, 2071000 + 50000 - 25000 - 15000 - 2000000);

      final newId = await repo.payday(plan, at: DateTime(2027, 1, 2));
      final next = await repo.summary(newId);
      expect(next.find(meals)!.remaining, 900000 + 25000);
      expect(next.find(fuel)!.remaining, 400000 + 15000);
      expect(next.reserve, ev.newReserve);

      expect((await repo.cycle(old.cycle.id)).status, CycleStatus.closed);
      final e = (await repo.searchExpenses(cycleId: old.cycle.id)).first;
      expect(() => repo.deleteExpense(e.id), throwsStateError);
    });

    test('allocation above net salary is rejected and nothing changes', () async {
      final old = await active();
      final meals = await envelopeId('Makan & Minum');
      final plan = PaydayPlan(
        baseSalary: 5000000,
        deductions: const [SalaryLine('Denda', 100000)],
        allocations: {meals: 4950000},
      );
      expect(evaluatePayday(old, plan).isValid, isFalse);
      expect(() => repo.payday(plan), throwsStateError);
      expect((await repo.activeCycle())!.id, old.cycle.id);
    });

    test('deficits: from salary, from same envelope, from leftover', () async {
      final meals = await envelopeId('Makan & Minum');
      final fuel = await envelopeId('Bensin');
      final service = await envelopeId('Servis Kendaraan');
      final day = DateTime(2026, 12, 20);
      await repo.addExpense(envelopeId: meals, date: day, amount: 848000 + 40000);
      await repo.addExpense(envelopeId: fuel, date: day, amount: 350000 + 30000);
      await repo.addExpense(envelopeId: service, date: day, amount: 200000 + 20000);

      final old = await active();
      expect(old.deficits.length, 3);

      final plan = PaydayPlan(
        baseSalary: 5000000,
        deficitHandling: {
          meals: DeficitHandling.fromSalary,
          fuel: DeficitHandling.fromSameEnvelope,
          service: DeficitHandling.fromLeftover,
        },
        allocations: {meals: 4960000},
      );
      final ev = evaluatePayday(old, plan);
      expect(ev.isValid, isTrue, reason: ev.errors.join());
      expect(ev.allocationLimit, 4960000);
      expect(ev.deficitFromLeftover, 20000);
      expect(ev.newReserve, old.distributableLeftover - 20000);

      final next = await repo.summary(await repo.payday(plan));
      expect(next.find(fuel)!.remaining, -30000);
      expect(next.cycle.deficitFromSalary, 40000);

      expect(evaluatePayday(old, PaydayPlan(baseSalary: 5000000)).isValid, isFalse);
    });

    test('undo payday only before the new cycle has records', () async {
      final oldId = (await repo.activeCycle())!.id;
      final dest = (await repo.destinations()).first.id;
      await repo.payday(PaydayPlan(baseSalary: 5000000, leftoverToDestinations: {dest: 10000}));
      expect(await repo.canUndoPayday(), isTrue);

      await repo.undoPayday();
      final c = (await repo.activeCycle())!;
      expect(c.id, oldId);
      expect(c.closedAt, isNull);
      expect((await repo.summary(oldId)).reserve, 50000);
      expect((await repo.movements(oldId)).where((m) => m.fromPayday), isEmpty);

      await repo.payday(PaydayPlan(baseSalary: 5000000));
      await repo.addExpense(envelopeId: await envelopeId('Bensin'), date: DateTime.now(), amount: 10000);
      expect(await repo.canUndoPayday(), isFalse);
      expect(repo.undoPayday, throwsStateError);
    });
  });

  group('Other features', () {
    setUp(() => seedDemo(repo));

    test('checklist, income, reserve to envelope and to destination', () async {
      final internet = await envelopeId('Internet Rumah');
      await repo.uncheck(internet);
      expect((await active()).find(internet)!.remaining, 300000);
      await repo.check(envelopeId: internet, amount: 300000);
      expect((await active()).find(internet)!.checked, isTrue);

      final meals = await envelopeId('Makan & Minum');
      await repo.addIncome({meals: 50000}, note: 'Uang kaget');
      await repo.useReserve(toEnvelopeId: meals, amount: 30000);
      final dest = (await repo.destinations()).first.id;
      await repo.sendToDestination(destinationId: dest, amount: 20000);
      final s = await active();
      expect(s.find(meals)!.remaining, 848000 + 50000 + 30000);
      expect(s.reserve, 0);
    });

    test('spending pace', () {
      final p = computePace(
        start: DateTime(2026, 12, 1, 9),
        now: DateTime(2026, 12, 5, 20),
        spent: 50000,
        remaining: 100000,
      );
      expect(p.daysElapsed, 5);
      expect(p.dailyAverage, 10000);
      expect(p.daysLeft, 10);
    });

    test('note suggestions and quick amounts', () async {
      final meals = await envelopeId('Makan & Minum');
      await repo.addExpense(envelopeId: meals, date: DateTime.now(), amount: 5100, note: 'Ngopi');
      await repo.addExpense(envelopeId: meals, date: DateTime.now(), amount: 5100, note: 'ngopi');
      final s = await repo.noteSuggestions('ng');
      expect(s.first.note.toLowerCase(), 'ngopi');
      expect(s.first.envelopeId, meals);
      expect(await repo.quickAmounts(meals), contains(5100));
    });

    test('has-expense check ignores checklist payments', () async {
      expect(await repo.hasExpenseOn(DateTime(2026, 12, 1)), isTrue);
      expect(await repo.hasExpenseOn(DateTime(2026, 12, 2)), isFalse);
    });

    test('retention: cycles older than a year are found and deletable', () async {
      final oldId = (await repo.activeCycle())!.id;
      await repo.payday(PaydayPlan(baseSalary: 5000000), at: DateTime(2026, 12, 31));
      expect(await repo.expiredCycles(DateTime(2027, 6, 1)), isEmpty);
      final expired = await repo.expiredCycles(DateTime(2028, 1, 2));
      expect(expired.map((c) => c.id), [oldId]);
      await repo.deleteCycles([oldId]);
      expect(await repo.searchExpenses(cycleId: oldId), isEmpty);
      expect((await repo.cycles()).length, 1);
    });

    test('backup export → import round-trips', () async {
      final json = await repo.exportJson();
      final before = await active();

      final db2 = AppDatabase(NativeDatabase.memory());
      final repo2 = Repository(db2);
      await repo2.addGroup('will be replaced');
      await repo2.importJson(json);
      final after = await repo2.summary((await repo2.activeCycle())!.id);
      expect(after.totalRemaining, before.totalRemaining);
      expect(after.reserve, before.reserve);
      expect((await repo2.groups()).length, 3);
      await db2.close();
      expect(() => repo.importJson('{"app":"other"}'), throwsFormatException);
    });
  });
}
