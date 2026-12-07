import '../data/database.dart';

/// State of one envelope within one cycle. Everything is derived, never stored.
class EnvelopeSummary {
  EnvelopeSummary({
    required this.envelope,
    required this.allocated,
    required this.incoming,
    required this.outgoing,
    required this.spent,
    required this.checked,
  });

  final Envelope envelope;

  /// Allocation set at payday.
  final int allocated;

  /// Money moved in: transfers, income, carried leftover, reserve.
  final int incoming;

  /// Money moved out other than spending: transfers, destinations, carried deficit.
  final int outgoing;

  /// Total spent (expenses, adjustments and checklist payments).
  final int spent;

  /// For checklist envelopes: marked as paid in this cycle.
  final bool checked;

  /// Allocation after all money movements.
  int get budget => allocated + incoming - outgoing;

  int get remaining => budget - spent;

  bool get isDeficit => remaining < 0;
}

class CycleSummary {
  CycleSummary({required this.cycle, required this.envelopes, required this.reserve});

  final Cycle cycle;
  final List<EnvelopeSummary> envelopes;

  /// Reserve money not yet used or sent out in this cycle.
  final int reserve;

  int get totalAllocated => envelopes.fold(0, (a, e) => a + e.allocated);
  int get totalBudget => envelopes.fold(0, (a, e) => a + e.budget);
  int get totalSpent => envelopes.fold(0, (a, e) => a + e.spent);
  int get totalRemaining => envelopes.fold(0, (a, e) => a + e.remaining);

  /// Positive envelope remainders plus reserve: what can be distributed at payday.
  int get distributableLeftover => envelopes.fold(0, (a, e) => a + (e.remaining > 0 ? e.remaining : 0)) + reserve;

  List<EnvelopeSummary> get deficits => envelopes.where((e) => e.isDeficit).toList();

  EnvelopeSummary? find(int envelopeId) {
    for (final e in envelopes) {
      if (e.envelope.id == envelopeId) return e;
    }
    return null;
  }
}

/// Builds the summary of one cycle from its raw rows.
///
/// Archived envelopes are only included when they have activity in the cycle.
CycleSummary summarizeCycle({
  required Cycle cycle,
  required List<Envelope> envelopes,
  required List<EnvelopeGroup> groups,
  required List<Allocation> allocations,
  required List<Expense> expenses,
  required List<Movement> movements,
}) {
  final allocated = <int, int>{};
  final incoming = <int, int>{};
  final outgoing = <int, int>{};
  final spent = <int, int>{};
  final checked = <int>{};
  var reserve = cycle.reserveIn;

  void add(Map<int, int> m, int? id, int n) {
    if (id == null) return;
    m[id] = (m[id] ?? 0) + n;
  }

  for (final a in allocations) {
    if (a.cycleId == cycle.id) add(allocated, a.envelopeId, a.amount);
  }
  for (final e in expenses) {
    if (e.cycleId != cycle.id) continue;
    add(spent, e.envelopeId, e.amount);
    if (e.kind == ExpenseKind.checklist) checked.add(e.envelopeId);
  }
  for (final m in movements) {
    if (m.cycleId != cycle.id) continue;
    switch (m.kind) {
      case MovementKind.transfer:
        add(outgoing, m.fromEnvelopeId, m.amount);
        add(incoming, m.toEnvelopeId, m.amount);
      case MovementKind.income:
      case MovementKind.carryIn:
        add(incoming, m.toEnvelopeId, m.amount);
      case MovementKind.fromReserve:
        add(incoming, m.toEnvelopeId, m.amount);
        reserve -= m.amount;
      case MovementKind.toDestination:
        if (m.fromEnvelopeId == null) {
          reserve -= m.amount;
        } else {
          add(outgoing, m.fromEnvelopeId, m.amount);
        }
      case MovementKind.carryDeficit:
        add(outgoing, m.fromEnvelopeId, m.amount);
      case MovementKind.closingToDestination:
      case MovementKind.closingCoverDeficit:
        // Closing notes only.
        break;
    }
  }

  final active = <int>{...allocated.keys, ...incoming.keys, ...outgoing.keys, ...spent.keys};
  final groupOrder = {for (final g in groups) g.id: g.sortOrder};
  final list = envelopes.where((e) => !e.archived || active.contains(e.id)).toList()
    ..sort((a, b) {
      final g = (groupOrder[a.groupId] ?? 0).compareTo(groupOrder[b.groupId] ?? 0);
      if (g != 0) return g;
      final o = a.sortOrder.compareTo(b.sortOrder);
      return o != 0 ? o : a.id.compareTo(b.id);
    });

  return CycleSummary(
    cycle: cycle,
    reserve: reserve,
    envelopes: [
      for (final e in list)
        EnvelopeSummary(
          envelope: e,
          allocated: allocated[e.id] ?? 0,
          incoming: incoming[e.id] ?? 0,
          outgoing: outgoing[e.id] ?? 0,
          spent: spent[e.id] ?? 0,
          checked: checked.contains(e.id),
        ),
    ],
  );
}

/// Spending pace since payday (replaces a "daily allowance", because the
/// next payday date is unknown — a cycle ends only when Payday is pressed).
class SpendingPace {
  SpendingPace({required this.daysElapsed, required this.dailyAverage, this.daysLeft});

  final int daysElapsed;
  final int dailyAverage;

  /// How many more days the remainder lasts at this pace; null when nothing spent yet.
  final int? daysLeft;
}

int daysElapsed(DateTime start, DateTime now) {
  final a = DateTime(start.year, start.month, start.day);
  final b = DateTime(now.year, now.month, now.day);
  final d = b.difference(a).inDays + 1;
  return d < 1 ? 1 : d;
}

SpendingPace computePace({required DateTime start, required DateTime now, required int spent, required int remaining}) {
  final days = daysElapsed(start, now);
  final avg = (spent / days).round();
  int? left;
  if (avg > 0) left = remaining <= 0 ? 0 : remaining ~/ avg;
  return SpendingPace(daysElapsed: days, dailyAverage: avg, daysLeft: left);
}
