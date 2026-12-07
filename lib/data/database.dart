import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// `spending` envelopes are reduced per expense; `checklist` envelopes are
/// simply ticked as paid (rent, insurance, savings transfers…).
enum EnvelopeMode { spending, checklist }

enum CycleStatus { active, closed }

enum SalaryItemType { deduction, addition }

enum ExpenseKind {
  /// Regular expense entered from the form.
  expense,

  /// Difference created by "adjust balance". May be negative.
  adjustment,

  /// Payment of a checklist envelope.
  checklist,
}

enum MovementKind {
  /// Move money between envelopes. fromEnvelope → toEnvelope.
  transfer,

  /// Unexpected income added to an envelope. toEnvelope.
  income,

  /// Leftover of the previous cycle put into an envelope at payday. toEnvelope.
  carryIn,

  /// Reserve money used for an envelope mid-cycle. toEnvelope.
  fromReserve,

  /// Money sent to an outside destination (bank/e-wallet).
  /// fromEnvelope, or null = from reserve.
  toDestination,

  /// Previous cycle's deficit charged to the same envelope. fromEnvelope.
  carryDeficit,

  /// Closing note in the old cycle: leftover sent to a destination. Not part of balances.
  closingToDestination,

  /// Closing note in the old cycle: deficit covered from leftover. Not part of balances.
  closingCoverDeficit,
}

@DataClassName('EnvelopeGroup')
class EnvelopeGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('Envelope')
class Envelopes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get groupId => integer().references(EnvelopeGroups, #id)();
  TextColumn get name => text()();
  TextColumn get mode => textEnum<EnvelopeMode>()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Planned allocation used at the next payday.
  IntColumn get planned => integer().withDefault(const Constant(0))();
}

@DataClassName('Destination')
class Destinations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('Cycle')
class Cycles extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get status => textEnum<CycleStatus>()();
  IntColumn get baseSalary => integer().withDefault(const Constant(0))();

  /// Reserve carried over from the previous cycle.
  IntColumn get reserveIn => integer().withDefault(const Constant(0))();

  /// Previous deficits charged to this cycle's salary (lowers the allocation limit).
  IntColumn get deficitFromSalary => integer().withDefault(const Constant(0))();

  /// The cycle closed when this one was opened. Used to undo a payday.
  IntColumn get previousCycleId => integer().nullable()();
}

@DataClassName('SalaryItem')
class SalaryItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId => integer().references(Cycles, #id)();
  TextColumn get type => textEnum<SalaryItemType>()();
  TextColumn get name => text()();
  IntColumn get amount => integer()();
}

@DataClassName('Allocation')
class Allocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId => integer().references(Cycles, #id)();
  IntColumn get envelopeId => integer().references(Envelopes, #id)();
  IntColumn get amount => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {cycleId, envelopeId},
  ];
}

@DataClassName('Expense')
class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId => integer().references(Cycles, #id)();
  IntColumn get envelopeId => integer().references(Envelopes, #id)();
  DateTimeColumn get date => dateTime()();

  /// Positive = money out. Adjustments may be negative.
  IntColumn get amount => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get kind => textEnum<ExpenseKind>()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('Movement')
class Movements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cycleId => integer().references(Cycles, #id)();
  TextColumn get kind => textEnum<MovementKind>()();
  DateTimeColumn get date => dateTime()();
  @ReferenceName('outgoingMovements')
  IntColumn get fromEnvelopeId => integer().nullable().references(Envelopes, #id)();
  @ReferenceName('incomingMovements')
  IntColumn get toEnvelopeId => integer().nullable().references(Envelopes, #id)();
  IntColumn get destinationId => integer().nullable().references(Destinations, #id)();
  IntColumn get amount => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Created by the payday process (removed when the payday is undone).
  BoolColumn get fromPayday => boolean().withDefault(const Constant(false))();
}

@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [EnvelopeGroups, Envelopes, Destinations, Cycles, SalaryItems, Allocations, Expenses, Movements, Settings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'monthly_finance'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Tables in insert-safe order (parents first). Used by backup/restore.
  List<TableInfo<Table, Object?>> get orderedTables => [
    envelopeGroups,
    envelopes,
    destinations,
    cycles,
    salaryItems,
    allocations,
    expenses,
    movements,
    settings,
  ];
}
