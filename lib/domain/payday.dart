import 'summary.dart';

/// How a deficit envelope is settled at payday.
enum DeficitHandling {
  /// Lowers the new salary (allocation limit).
  fromSalary,

  /// Lowers the same envelope in the new cycle.
  fromSameEnvelope,

  /// Covered from the old cycle's leftover.
  fromLeftover,
}

class SalaryLine {
  const SalaryLine(this.name, this.amount);
  final String name;
  final int amount;
}

/// Every choice made in the payday wizard. Changes nothing until executed.
class PaydayPlan {
  PaydayPlan({
    required this.baseSalary,
    this.deductions = const [],
    this.additions = const [],
    this.deficitHandling = const {},
    this.leftoverToEnvelopes = const {},
    this.leftoverToDestinations = const {},
    this.allocations = const {},
  });

  final int baseSalary;
  final List<SalaryLine> deductions;
  final List<SalaryLine> additions;

  /// envelopeId → handling. Missing deficit envelopes are "not chosen yet".
  final Map<int, DeficitHandling> deficitHandling;

  /// envelopeId → leftover amount added to that envelope in the new cycle.
  final Map<int, int> leftoverToEnvelopes;

  /// destinationId → leftover amount sent out.
  final Map<int, int> leftoverToDestinations;

  /// envelopeId → allocation for the new cycle.
  final Map<int, int> allocations;
}

class PaydayEvaluation {
  PaydayEvaluation({
    required this.leftover,
    required this.deficitFromSalary,
    required this.deficitFromEnvelopes,
    required this.deficitFromLeftover,
    required this.distributable,
    required this.toEnvelopes,
    required this.toDestinations,
    required this.newReserve,
    required this.netSalary,
    required this.allocationLimit,
    required this.totalAllocated,
    required this.errors,
  });

  /// Positive envelope remainders + reserve of the old cycle.
  final int leftover;
  final int deficitFromSalary;
  final int deficitFromEnvelopes;
  final int deficitFromLeftover;

  /// Leftover still distributable after covering deficits.
  final int distributable;
  final int toEnvelopes;
  final int toDestinations;

  /// Leftover kept as reserve (carried to the new cycle, shown in the recap).
  final int newReserve;

  final int netSalary;

  /// Net salary minus deficits charged to salary.
  final int allocationLimit;
  final int totalAllocated;

  int get unallocated => allocationLimit - totalAllocated;

  /// User-facing messages (Indonesian).
  final List<String> errors;

  bool get isValid => errors.isEmpty;
}

int _sum(Iterable<int> xs) => xs.fold(0, (a, b) => a + b);

PaydayEvaluation evaluatePayday(CycleSummary old, PaydayPlan plan) {
  final errors = <String>[];

  var fromSalary = 0, fromEnvelopes = 0, fromLeftover = 0;
  for (final e in old.deficits) {
    final n = -e.remaining;
    switch (plan.deficitHandling[e.envelope.id]) {
      case DeficitHandling.fromSalary:
        fromSalary += n;
      case DeficitHandling.fromSameEnvelope:
        fromEnvelopes += n;
        if (e.envelope.archived) {
          errors.add('${e.envelope.name} sudah diarsipkan, minusnya tidak bisa dipotong dari pos yang sama.');
        }
      case DeficitHandling.fromLeftover:
        fromLeftover += n;
      case null:
        errors.add('Pilih cara menutup minus ${e.envelope.name}.');
    }
  }

  final leftover = old.distributableLeftover;
  final distributable = leftover - fromLeftover;
  if (distributable < 0) {
    errors.add('Sisa siklus lama tidak cukup untuk menutup minus yang dipilih "dari sisa".');
  }

  if ([...plan.leftoverToEnvelopes.values, ...plan.leftoverToDestinations.values].any((v) => v < 0)) {
    errors.add('Nominal pembagian sisa tidak boleh negatif.');
  }
  final toEnvelopes = _sum(plan.leftoverToEnvelopes.values);
  final toDestinations = _sum(plan.leftoverToDestinations.values);
  final reserve = distributable - toEnvelopes - toDestinations;
  if (distributable >= 0 && reserve < 0) {
    errors.add('Pembagian sisa melebihi sisa yang tersedia.');
  }

  if (plan.baseSalary < 0) errors.add('Gaji pokok tidak boleh negatif.');
  final net = plan.baseSalary - _sum(plan.deductions.map((e) => e.amount)) + _sum(plan.additions.map((e) => e.amount));
  final limit = net - fromSalary;

  if (plan.allocations.values.any((v) => v < 0)) errors.add('Alokasi tidak boleh negatif.');
  final total = _sum(plan.allocations.values);
  if (total > limit) errors.add('Total alokasi melebihi dana yang tersedia.');

  return PaydayEvaluation(
    leftover: leftover,
    deficitFromSalary: fromSalary,
    deficitFromEnvelopes: fromEnvelopes,
    deficitFromLeftover: fromLeftover,
    distributable: distributable,
    toEnvelopes: toEnvelopes,
    toDestinations: toDestinations,
    newReserve: reserve < 0 ? 0 : reserve,
    netSalary: net,
    allocationLimit: limit,
    totalAllocated: total,
    errors: errors,
  );
}
