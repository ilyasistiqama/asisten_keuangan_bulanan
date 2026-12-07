import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/repository.dart';
import '../domain/summary.dart';
import '../services/app_lock.dart';
import '../services/reminder.dart';

/// Overridden in main.dart.
final repositoryProvider = Provider<Repository>((ref) => throw UnimplementedError());
final reminderProvider = Provider<Reminder>((ref) => throw UnimplementedError());
final appLockProvider = Provider<AppLock>((ref) => AppLock());

/// Runs [load] now and again whenever the database changes.
Stream<T> watchQuery<T>(Repository repo, Future<T> Function() load) async* {
  yield await load();
  await for (final _ in repo.changes) {
    yield await load();
  }
}

class MasterData {
  MasterData({required this.groups, required this.envelopes, required this.destinations});

  final List<EnvelopeGroup> groups;
  final List<Envelope> envelopes;
  final List<Destination> destinations;

  List<EnvelopeGroup> get activeGroups => groups.where((g) => !g.archived).toList();
  List<Envelope> get activeEnvelopes => envelopes.where((e) => !e.archived).toList();
  List<Destination> get activeDestinations => destinations.where((d) => !d.archived).toList();

  Envelope? envelope(int? id) => envelopes.where((e) => e.id == id).firstOrNull;
  EnvelopeGroup? group(int? id) => groups.where((g) => g.id == id).firstOrNull;
  Destination? destination(int? id) => destinations.where((d) => d.id == id).firstOrNull;

  /// Active envelopes grouped in group order; empty groups omitted.
  List<(EnvelopeGroup, List<Envelope>)> envelopesByGroup({bool Function(Envelope)? where}) => [
    for (final g in activeGroups)
      (g, activeEnvelopes.where((e) => e.groupId == g.id && (where?.call(e) ?? true)).toList()),
  ].where((x) => x.$2.isNotEmpty).toList();
}

final masterDataProvider = StreamProvider<MasterData>((ref) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(
    repo,
    () async => MasterData(
      groups: await repo.groups(),
      envelopes: await repo.envelopes(),
      destinations: await repo.destinations(),
    ),
  );
});

class HomeData {
  HomeData({
    required this.summary,
    required this.canUndoPayday,
    required this.expiredCycleCount,
    required this.lastBackupAt,
  });

  final CycleSummary? summary;
  final bool canUndoPayday;
  final int expiredCycleCount;
  final DateTime? lastBackupAt;

  /// A payday happened and no backup was made since.
  bool get needsBackup {
    final s = summary;
    if (s == null || s.cycle.previousCycleId == null) return false;
    final b = lastBackupAt;
    return b == null || b.isBefore(s.cycle.startedAt);
  }
}

final homeDataProvider = StreamProvider<HomeData>((ref) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, () async {
    final c = await repo.activeCycle();
    return HomeData(
      summary: c == null ? null : await repo.summary(c.id),
      canUndoPayday: await repo.canUndoPayday(),
      expiredCycleCount: (await repo.expiredCycles()).length,
      lastBackupAt: DateTime.tryParse(await repo.getSetting(SettingKey.lastBackupAt) ?? ''),
    );
  });
});

final cyclesProvider = StreamProvider<List<Cycle>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, repo.cycles);
});

final cycleSummaryProvider = StreamProvider.family<CycleSummary, int>((ref, id) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, () => repo.summary(id));
});

final settingProvider = StreamProvider.family<String?, String>((ref, key) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, () => repo.getSetting(key));
});

/// Expenses and movements of one envelope in one cycle.
final envelopeHistoryProvider = StreamProvider.family<(List<Expense>, List<Movement>), ({int cycleId, int envelopeId})>(
  (ref, key) {
    final repo = ref.watch(repositoryProvider);
    return watchQuery(repo, () async {
      final expenses = await repo.searchExpenses(cycleId: key.cycleId, envelopeId: key.envelopeId);
      final moves = (await repo.movements(key.cycleId))
          .where((m) => m.fromEnvelopeId == key.envelopeId || m.toEnvelopeId == key.envelopeId)
          .toList();
      return (expenses, moves);
    });
  },
);

final expiredCyclesProvider = StreamProvider<List<Cycle>>((ref) {
  final repo = ref.watch(repositoryProvider);
  return watchQuery(repo, () => repo.expiredCycles());
});
