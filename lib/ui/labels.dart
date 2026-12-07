import '../data/database.dart';
import '../state/providers.dart';
import '../util/format.dart';

/// User-facing (Indonesian) labels for domain values.

String expenseKindLabel(ExpenseKind k) => switch (k) {
  ExpenseKind.expense => 'Pengeluaran',
  ExpenseKind.adjustment => 'Penyesuaian saldo',
  ExpenseKind.checklist => 'Sudah dibayar',
};

String envelopeModeLabel(EnvelopeMode m) => switch (m) {
  EnvelopeMode.spending => 'Dipotong per pengeluaran',
  EnvelopeMode.checklist => 'Cukup dicentang (sekali bayar)',
};

String movementLabel(Movement m, MasterData master) {
  String env(int? id) => master.envelope(id)?.name ?? '?';
  String dest(int? id) => master.destination(id)?.name ?? '?';
  final note = m.note.isEmpty ? '' : ' · ${m.note}';
  return switch (m.kind) {
        MovementKind.transfer => 'Talangi ${env(m.fromEnvelopeId)} → ${env(m.toEnvelopeId)}',
        MovementKind.income => 'Dana masuk ke ${env(m.toEnvelopeId)}',
        MovementKind.carryIn => 'Sisa siklus lalu ke ${env(m.toEnvelopeId)}',
        MovementKind.fromReserve => 'Dana mengendap ke ${env(m.toEnvelopeId)}',
        MovementKind.toDestination =>
          m.fromEnvelopeId == null
              ? 'Dana mengendap dikirim ke ${dest(m.destinationId)}'
              : '${env(m.fromEnvelopeId)} dikirim ke ${dest(m.destinationId)}',
        MovementKind.carryDeficit => 'Minus siklus lalu dipotong dari ${env(m.fromEnvelopeId)}',
        MovementKind.closingToDestination => 'Sisa saat gajian dikirim ke ${dest(m.destinationId)}',
        MovementKind.closingCoverDeficit => 'Minus ${env(m.toEnvelopeId)} ditutup dari sisa',
      } +
      note;
}

String cycleLabel(Cycle c) {
  final end = c.closedAt == null ? 'sekarang' : formatDateShort(c.closedAt!);
  return '${formatDateShort(c.startedAt)} – $end ${c.startedAt.year}';
}
